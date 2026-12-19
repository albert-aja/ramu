package com.ramu.modules.payments.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.common.MoneyUtils;
import com.ramu.common.idempotency.IdempotencyService;
import com.ramu.modules.audit.service.AuditService;
import com.ramu.modules.finance.service.FinanceService;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.service.ManagerPinService;
import com.ramu.modules.inventory.dto.InventoryRequests.LowStockAlert;
import com.ramu.modules.inventory.entity.RecipeItem;
import com.ramu.modules.inventory.mapper.RecipeItemMapper;
import com.ramu.modules.inventory.service.InventoryService;
import com.ramu.modules.kds.service.KdsService;
import com.ramu.modules.loyalty.service.LoyaltyService;
import com.ramu.modules.orders.entity.Order;
import com.ramu.modules.orders.entity.OrderItem;
import com.ramu.modules.orders.entity.OrderItemModifier;
import com.ramu.modules.orders.mapper.OrderItemMapper;
import com.ramu.modules.orders.mapper.OrderItemModifierMapper;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.service.OutletService;
import com.ramu.modules.payments.entity.CashSession;
import com.ramu.modules.payments.entity.Payment;
import com.ramu.modules.payments.mapper.CashSessionMapper;
import com.ramu.modules.payments.mapper.PaymentMapper;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.*;

@Service
@RequiredArgsConstructor
public class PaymentService {

    private final OrderMapper orderMapper;
    private final OrderItemMapper orderItemMapper;
    private final OrderItemModifierMapper orderItemModifierMapper;
    private final PaymentMapper paymentMapper;
    private final CashSessionMapper cashSessionMapper;
    private final RecipeItemMapper recipeItemMapper;
    private final OutletService outletService;
    private final LoyaltyService loyaltyService;
    private final InventoryService inventoryService;
    private final FinanceService financeService;
    private final KdsService kdsService;
    private final ManagerPinService managerPinService;
    private final AuditService auditService;
    private final IdempotencyService idempotencyService;

    /**
     * Atomic payment capture. Executes inside a single transaction:
     * 1. Idempotency replay check
     * 2. Lock order row (SELECT ... FOR UPDATE) & verify exact payment leg sum == total
     * 3. Record payment legs (supporting split/multi-method payments)
     * 4. Credit customer loyalty points (floor(total / earnDivisor))
     * 5. Deduct base menu item + modifier recipe quantities (negative stock allowed)
     * 6. Post sales income to finance_ledger
     * 7. Move order to 'queued' & emit safe Realtime order_status_events projection
     * 8. Save idempotency response snapshot
     */
    @Transactional
    public PaymentCaptureResponse capturePayment(
            UUID orderId,
            String idempotencyKey,
            CapturePaymentRequest req,
            UUID actorStaffId
    ) {
        String scope = "PAYMENT_CAPTURE:" + orderId;
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            Optional<PaymentCaptureResponse> cached =
                    idempotencyService.findExisting(scope, idempotencyKey, PaymentCaptureResponse.class);
            if (cached.isPresent()) {
                return cached.get();
            }
        }

        Order order = orderMapper.selectByIdForUpdate(orderId);
        if (order == null) {
            throw ApiException.notFound("Order not found: " + orderId);
        }
        if ("cancelled".equals(order.getStatus())) {
            throw ApiException.conflict(ErrorCode.ORDER_INVALID_STATE, "Cannot pay a cancelled order");
        }
        if (!"pending_payment".equals(order.getStatus())) {
            throw ApiException.conflict(ErrorCode.ORDER_ALREADY_PAID,
                    "Order is already paid/in status: " + order.getStatus());
        }

        BigDecimal legSum = MoneyUtils.zeroMoney();
        for (PaymentLegRequest leg : req.payments()) {
            legSum = legSum.add(MoneyUtils.scaleMoney(leg.amount()));
        }
        BigDecimal expectedTotal = MoneyUtils.scaleMoney(order.getTotalAmount());
        if (legSum.compareTo(expectedTotal) != 0) {
            throw ApiException.badRequest(ErrorCode.PAYMENT_AMOUNT_MISMATCH,
                    "Payment sum " + legSum + " does not match order total " + expectedTotal);
        }

        if (req.cashSessionId() != null) {
            CashSession session = cashSessionMapper.selectById(req.cashSessionId());
            if (session == null || !"open".equals(session.getStatus())) {
                throw ApiException.conflict(ErrorCode.CASH_SESSION_REQUIRED, "Provided cash session is not open");
            }
        }

        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        List<Payment> recorded = new ArrayList<>();
        int legIdx = 0;
        for (PaymentLegRequest leg : req.payments()) {
            Payment p = new Payment();
            p.setId(UUID.randomUUID());
            p.setOrderId(order.getId());
            p.setOutletId(order.getOutletId());
            p.setCashSessionId("cash".equals(leg.method()) ? req.cashSessionId() : null);
            p.setMethod(leg.method());
            p.setAmount(MoneyUtils.scaleMoney(leg.amount()));
            p.setStatus("paid");
            p.setExternalRef(leg.externalRef());
            p.setIdempotencyKey(idempotencyKey != null && !idempotencyKey.isBlank()
                    ? idempotencyKey.trim() + ":" + legIdx
                    : null);
            p.setActorStaffId(actorStaffId);
            p.setPaidAt(now);
            p.setCreatedAt(now);
            paymentMapper.insert(p);
            recorded.add(p);
            legIdx++;
        }

        Outlet outlet = outletService.getById(order.getOutletId());
        long pointsEarned = loyaltyService.creditOrderPoints(
                order.getCustomerId(),
                order.getOutletId(),
                order.getId(),
                expectedTotal,
                outlet.getLoyaltyEarnDivisor()
        );

        Map<UUID, BigDecimal> requiredInventory = computeRecipeRequirements(order.getId());
        List<LowStockAlert> lowStockAlerts = inventoryService.deductForOrder(
                order.getOutletId(), order.getId(), requiredInventory, actorStaffId);

        if (expectedTotal.compareTo(BigDecimal.ZERO) > 0) {
            financeService.recordEntry(
                    order.getOutletId(),
                    "income",
                    "sales",
                    expectedTotal,
                    order.getCurrencyCode(),
                    order.getBusinessDate() != null ? order.getBusinessDate() : LocalDate.now(ZoneOffset.UTC),
                    "Order sale " + order.getDisplayCode(),
                    "order",
                    order.getId(),
                    actorStaffId
            );
        }

        order.setStatus("queued");
        order.setPointsEarned(pointsEarned);
        order.setPaidAt(now);
        order.setUpdatedAt(now);
        orderMapper.updateById(order);

        kdsService.publishEvent(
                order,
                null,
                "queued",
                "ORDER_QUEUED",
                Map.of("paymentCount", recorded.size())
        );

        PaymentCaptureResponse response = new PaymentCaptureResponse(
                order.getId(),
                order.getDisplayCode(),
                order.getStatus(),
                expectedTotal,
                pointsEarned,
                recorded,
                lowStockAlerts
        );
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            idempotencyService.save(scope, idempotencyKey, 200, response);
        }
        return response;
    }

    @Transactional
    public Payment refundPayment(UUID paymentId, RefundRequest req) {
        Payment p = paymentMapper.selectById(paymentId);
        if (p == null) {
            throw ApiException.notFound("Payment not found: " + paymentId);
        }
        Staff approver = managerPinService.verifyPin(p.getOutletId(), req.managerPin());
        if (!"paid".equals(p.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Only paid payments can be refunded");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        p.setStatus("refunded");
        p.setRefundedAt(now);
        p.setRefundReason(req.reason());
        paymentMapper.updateById(p);

        Order order = orderMapper.selectById(p.getOrderId());
        String currency = order != null ? order.getCurrencyCode() : "IDR";
        financeService.recordEntry(
                p.getOutletId(),
                "expense",
                "refund",
                p.getAmount(),
                currency,
                LocalDate.now(ZoneOffset.UTC),
                "Refund payment " + p.getId() + ": " + req.reason(),
                "payment",
                p.getId(),
                approver.getId()
        );

        auditService.record(
                approver.getId(),
                p.getOutletId(),
                "PAYMENT_REFUND",
                "payment",
                p.getId(),
                Map.of(
                        "paymentId", p.getId().toString(),
                        "orderId", p.getOrderId().toString(),
                        "amount", p.getAmount().toPlainString(),
                        "reason", req.reason()
                )
        );
        return p;
    }

    private Map<UUID, BigDecimal> computeRecipeRequirements(UUID orderId) {
        List<OrderItem> items = orderItemMapper.selectList(
                new LambdaQueryWrapper<OrderItem>().eq(OrderItem::getOrderId, orderId));
        if (items.isEmpty()) {
            return Map.of();
        }
        Map<UUID, BigDecimal> totals = new HashMap<>();
        List<UUID> itemIds = items.stream().map(OrderItem::getId).toList();
        List<OrderItemModifier> allMods = orderItemModifierMapper.selectList(
                new LambdaQueryWrapper<OrderItemModifier>().in(OrderItemModifier::getOrderItemId, itemIds));
        Map<UUID, List<OrderItemModifier>> modsByItem = new HashMap<>();
        for (OrderItemModifier mod : allMods) {
            modsByItem.computeIfAbsent(mod.getOrderItemId(), k -> new ArrayList<>()).add(mod);
        }

        for (OrderItem item : items) {
            BigDecimal qty = BigDecimal.valueOf(item.getQty());
            List<RecipeItem> baseRecipes = recipeItemMapper.selectList(
                    new LambdaQueryWrapper<RecipeItem>().eq(RecipeItem::getMenuItemId, item.getMenuItemId()));
            for (RecipeItem r : baseRecipes) {
                totals.merge(r.getInventoryItemId(), r.getQtyRequired().multiply(qty), BigDecimal::add);
            }
            for (OrderItemModifier mod : modsByItem.getOrDefault(item.getId(), List.of())) {
                List<RecipeItem> modRecipes = recipeItemMapper.selectList(
                        new LambdaQueryWrapper<RecipeItem>().eq(RecipeItem::getModifierOptionId, mod.getModifierOptionId()));
                for (RecipeItem r : modRecipes) {
                    totals.merge(r.getInventoryItemId(), r.getQtyRequired().multiply(qty), BigDecimal::add);
                }
            }
        }
        return totals;
    }

    public record PaymentLegRequest(
            @NotBlank @Pattern(regexp = "cash|card|ewallet_qr|store_credit") String method,
            @NotNull @DecimalMin("0.01") BigDecimal amount,
            String externalRef
    ) {}

    public record CapturePaymentRequest(
            UUID cashSessionId,
            @NotEmpty @Valid List<PaymentLegRequest> payments
    ) {}

    public record RefundRequest(
            @NotBlank String managerPin,
            @NotBlank String reason
    ) {}

    public record PaymentCaptureResponse(
            UUID orderId,
            String displayCode,
            String orderStatus,
            BigDecimal totalPaid,
            long pointsEarned,
            List<Payment> payments,
            List<LowStockAlert> lowStockAlerts
    ) {}
}
