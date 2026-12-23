package com.ramu.modules.orders.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.common.MoneyUtils;
import com.ramu.common.idempotency.IdempotencyService;
import com.ramu.modules.menu.service.DailyStockService;
import com.ramu.modules.audit.service.AuditService;
import com.ramu.modules.finance.service.FinanceService;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.service.ManagerPinService;
import com.ramu.modules.kds.service.KdsService;
import com.ramu.modules.loyalty.entity.CustomerCoupon;
import com.ramu.modules.loyalty.mapper.CustomerCouponMapper;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.mapper.*;
import com.ramu.modules.orders.dto.OrderDtos.*;
import com.ramu.modules.orders.entity.Order;
import com.ramu.modules.orders.entity.OrderItem;
import com.ramu.modules.orders.entity.OrderItemModifier;
import com.ramu.modules.orders.mapper.OrderItemMapper;
import com.ramu.modules.orders.mapper.OrderItemModifierMapper;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.service.OutletService;
import com.ramu.modules.payments.entity.Payment;
import com.ramu.modules.payments.mapper.PaymentMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderMapper orderMapper;
    private final OrderItemMapper orderItemMapper;
    private final OrderItemModifierMapper orderItemModifierMapper;
    private final OutletService outletService;
    private final MenuItemMapper menuItemMapper;
    private final MenuCategoryMapper menuCategoryMapper;
    private final ModifierOptionMapper modifierOptionMapper;
    private final MenuItemModifierLinkMapper modifierLinkMapper;
    private final OutletMenuAvailabilityMapper availabilityMapper;
    private final CustomerCouponMapper couponMapper;
    private final PaymentMapper paymentMapper;
    private final FinanceService financeService;
    private final ManagerPinService managerPinService;
    private final AuditService auditService;
    private final KdsService kdsService;
    private final IdempotencyService idempotencyService;
    private final DailyStockService dailyStockService;

    /**
     * Creates an order with strictly server-side BigDecimal pricing, outlet 86 check,
     * price overrides, modifier link validation, coupon validation & locking, and
     * atomic daily outlet ticket number generation.
     */
    @Transactional
    public OrderDetailResponse createOrder(
            CreateOrderRequest req,
            String idempotencyKey,
            UUID customerIdOverride,
            UUID actorStaffId
    ) {
        String scope = "ORDER_CREATE:" + req.outletId();
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            Optional<OrderDetailResponse> existing = idempotencyService.findExisting(scope, idempotencyKey, OrderDetailResponse.class);
            if (existing.isPresent()) {
                return existing.get();
            }
        }

        Outlet outlet = outletService.getById(req.outletId());
        if (!Boolean.TRUE.equals(outlet.getIsActive())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Outlet is inactive");
        }

        UUID effectiveCustomerId = customerIdOverride != null ? customerIdOverride : req.customerId();
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        LocalDate businessDate = LocalDate.now(ZoneId.of(outlet.getTimezone()));
        Integer ticketNumber = orderMapper.nextTicketNumber(outlet.getId(), businessDate);
        String displayCode = outlet.getCode() + "-" + String.format("%03d", ticketNumber);

        Order order = new Order();
        order.setId(UUID.randomUUID());
        order.setOutletId(outlet.getId());
        order.setBusinessDate(businessDate);
        order.setTicketNumber(ticketNumber);
        order.setDisplayCode(displayCode);
        order.setCustomerId(effectiveCustomerId);
        order.setStaffId(actorStaffId);
        order.setDiningTableId(req.diningTableId());
        order.setChannel(req.channel());
        order.setFulfillmentType(req.fulfillmentType());
        order.setStatus("pending_payment");
        order.setCurrencyCode(outlet.getCurrencyCode());
        order.setTaxRate(outlet.getTaxRate());
        order.setPointsEarned(0L);
        order.setNotes(req.notes());
        order.setIdempotencyKey(idempotencyKey != null && !idempotencyKey.isBlank() ? idempotencyKey.trim() : null);
        order.setVersion(0);
        order.setCreatedAt(now);
        order.setUpdatedAt(now);

        PricedOrder priced = priceLines(outlet, req.items(), req.couponCode(), effectiveCustomerId, order.getId(), now);
        order.setAppliedCouponId(priced.appliedCouponId());
        order.setSubtotalAmount(priced.subtotal());
        order.setDiscountAmount(priced.discount());
        order.setTaxAmount(priced.tax());
        order.setTotalAmount(priced.total());
        orderMapper.insert(order);
        dailyStockService.exchange(outlet.getId(), businessDate, List.of(), lineItems(priced));

        for (OrderItemDetail detail : priced.details()) {
            detail.item().setOrderId(order.getId());
            orderItemMapper.insert(detail.item());
            for (OrderItemModifier mod : detail.modifiers()) {
                orderItemModifierMapper.insert(mod);
            }
        }

        if (priced.coupon() != null) {
            CustomerCoupon coupon = priced.coupon();
            coupon.setStatus("used");
            coupon.setRedeemedOrderId(order.getId());
            coupon.setUsedAt(now);
            coupon.setUpdatedAt(now);
            couponMapper.updateById(coupon);
        }

        OrderDetailResponse response = new OrderDetailResponse(order, priced.details());
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            idempotencyService.save(scope, idempotencyKey, 200, response);
        }
        return response;
    }

    @Transactional
    public OrderDetailResponse modifyOrder(UUID orderId, ModifyOrderRequest req) {
        Order order = orderMapper.selectByIdForUpdate(orderId);
        if (order == null) {
            throw ApiException.notFound("Order not found: " + orderId);
        }
        if (!"pending_payment".equals(order.getStatus())) {
            throw ApiException.conflict(ErrorCode.ORDER_INVALID_STATE,
                    "Only pending_payment orders can be modified");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);

        // Release previously applied coupon before recomputing
        if (order.getAppliedCouponId() != null) {
            releaseCoupon(order.getAppliedCouponId(), now);
            order.setAppliedCouponId(null);
        }

        // Remove old line items & modifiers
        List<OrderItem> oldItems = orderItems(orderId);
        orderItemMapper.delete(new LambdaQueryWrapper<OrderItem>().eq(OrderItem::getOrderId, orderId));

        Outlet outlet = outletService.getById(order.getOutletId());
        PricedOrder priced = priceLines(outlet, req.items(), req.couponCode(), order.getCustomerId(), orderId, now);

        order.setDiningTableId(req.diningTableId());
        order.setNotes(req.notes());
        order.setAppliedCouponId(priced.appliedCouponId());
        order.setSubtotalAmount(priced.subtotal());
        order.setDiscountAmount(priced.discount());
        order.setTaxAmount(priced.tax());
        order.setTotalAmount(priced.total());
        order.setUpdatedAt(now);
        orderMapper.updateById(order);
        dailyStockService.exchange(order.getOutletId(), order.getBusinessDate(), oldItems, lineItems(priced));

        for (OrderItemDetail detail : priced.details()) {
            detail.item().setOrderId(order.getId());
            orderItemMapper.insert(detail.item());
            for (OrderItemModifier mod : detail.modifiers()) {
                orderItemModifierMapper.insert(mod);
            }
        }
        if (priced.coupon() != null) {
            CustomerCoupon coupon = priced.coupon();
            coupon.setStatus("used");
            coupon.setRedeemedOrderId(order.getId());
            coupon.setUsedAt(now);
            coupon.setUpdatedAt(now);
            couponMapper.updateById(coupon);
        }
        return new OrderDetailResponse(order, priced.details());
    }

    /** Cancels one abandoned unpaid order. Rechecks under lock because it may have just been paid. */
    @Transactional
    public void expireUnpaidOrder(UUID orderId, OffsetDateTime cutoff) {
        Order order = orderMapper.selectByIdForUpdate(orderId);
        if (order == null || !"pending_payment".equals(order.getStatus()) || !order.getUpdatedAt().isBefore(cutoff)) {
            return;
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        releasePortions(order);
        if (order.getAppliedCouponId() != null) {
            releaseCoupon(order.getAppliedCouponId(), now);
        }
        String reason = "Unpaid order expired";
        order.setStatus("cancelled");
        order.setCancelledAt(now);
        order.setCancelReason(reason);
        order.setUpdatedAt(now);
        orderMapper.updateById(order);
        kdsService.publishEvent(order, null, null, "ORDER_CANCELLED", Map.of("reason", reason));
    }

    private void releasePortions(Order order) {
        dailyStockService.exchange(order.getOutletId(), order.getBusinessDate(), orderItems(order.getId()), List.of());
    }

    private List<OrderItem> orderItems(UUID orderId) {
        return orderItemMapper.selectList(new LambdaQueryWrapper<OrderItem>().eq(OrderItem::getOrderId, orderId));
    }

    private static List<OrderItem> lineItems(PricedOrder priced) {
        return priced.details().stream().map(OrderItemDetail::item).toList();
    }

    @Transactional
    public Order voidOrder(UUID orderId, VoidOrderRequest req) {
        Order order = orderMapper.selectByIdForUpdate(orderId);
        if (order == null) {
            throw ApiException.notFound("Order not found: " + orderId);
        }
        Staff approver = managerPinService.verifyPin(order.getOutletId(), req.managerPin());
        if ("cancelled".equals(order.getStatus())) {
            throw ApiException.conflict(ErrorCode.ORDER_INVALID_STATE, "Order already cancelled");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);

        // Void any paid payments and record offsetting expense
        List<Payment> payments = paymentMapper.selectList(new LambdaQueryWrapper<Payment>()
                .eq(Payment::getOrderId, orderId)
                .eq(Payment::getStatus, "paid"));
        for (Payment p : payments) {
            p.setStatus("voided");
            p.setRefundedAt(now);
            p.setRefundReason(req.reason());
            paymentMapper.updateById(p);

            financeService.recordEntry(order.getOutletId(), "expense", "refund", p.getAmount(),
                    order.getCurrencyCode(), LocalDate.now(ZoneOffset.UTC),
                    "Void payment for order " + order.getDisplayCode() + ": " + req.reason(),
                    "payment", p.getId(), approver.getId());
        }

        // Portions come back only if the kitchen has not started on them
        if ("pending_payment".equals(order.getStatus()) || "queued".equals(order.getStatus())) {
            releasePortions(order);
        }

        if (order.getAppliedCouponId() != null) {
            releaseCoupon(order.getAppliedCouponId(), now);
        }

        order.setStatus("cancelled");
        order.setCancelledAt(now);
        order.setCancelReason(req.reason());
        order.setUpdatedAt(now);
        orderMapper.updateById(order);

        Map<String, Object> auditPayload = new LinkedHashMap<>();
        auditPayload.put("orderId", order.getId().toString());
        auditPayload.put("displayCode", order.getDisplayCode());
        auditPayload.put("voidedPaymentCount", payments.size());
        auditPayload.put("reason", req.reason());
        auditService.record(approver.getId(), order.getOutletId(), "ORDER_VOID",
                "order", order.getId(), auditPayload);

        kdsService.publishEvent(order, null, null, "ORDER_CANCELLED",
                Map.of("reason", req.reason()));
        return order;
    }

    public OrderDetailResponse getOrderDetail(UUID orderId) {
        Order order = orderMapper.selectById(orderId);
        if (order == null) {
            throw ApiException.notFound("Order not found: " + orderId);
        }
        List<OrderItem> items = orderItemMapper.selectList(
                new LambdaQueryWrapper<OrderItem>().eq(OrderItem::getOrderId, orderId));
        List<UUID> itemIds = items.stream().map(OrderItem::getId).toList();
        Map<UUID, List<OrderItemModifier>> modsByItem = itemIds.isEmpty() ? Map.of() :
                orderItemModifierMapper.selectList(new LambdaQueryWrapper<OrderItemModifier>()
                                .in(OrderItemModifier::getOrderItemId, itemIds))
                        .stream()
                        .collect(Collectors.groupingBy(OrderItemModifier::getOrderItemId));
        List<OrderItemDetail> details = items.stream()
                .map(it -> new OrderItemDetail(it, modsByItem.getOrDefault(it.getId(), List.of())))
                .toList();
        return new OrderDetailResponse(order, details);
    }

    public List<Order> listCustomerOrders(UUID customerId) {
        return orderMapper.selectList(new LambdaQueryWrapper<Order>()
                .eq(Order::getCustomerId, customerId)
                .orderByDesc(Order::getCreatedAt));
    }

    public List<Order> listOutletOrders(UUID outletId, String status) {
        return orderMapper.selectList(new LambdaQueryWrapper<Order>()
                .eq(Order::getOutletId, outletId)
                .eq(status != null && !status.isBlank(), Order::getStatus, status)
                .orderByDesc(Order::getCreatedAt)
                .last("LIMIT 100"));
    }

    private PricedOrder priceLines(
            Outlet outlet,
            List<OrderLineRequest> lineRequests,
            String couponCode,
            UUID customerId,
            UUID orderId,
            OffsetDateTime now
    ) {
        BigDecimal subtotal = MoneyUtils.zeroMoney();
        List<OrderItemDetail> details = new ArrayList<>();
        Map<UUID, BigDecimal> unitPriceByMenuItem = new HashMap<>();

        for (OrderLineRequest line : lineRequests) {
            MenuItem menuItem = menuItemMapper.selectById(line.menuItemId());
            if (menuItem == null || !Boolean.TRUE.equals(menuItem.getIsActive())) {
                throw ApiException.notFound("Menu item not found or inactive: " + line.menuItemId());
            }
            OutletMenuAvailability avail = availabilityMapper.selectOne(
                    new LambdaQueryWrapper<OutletMenuAvailability>()
                            .eq(OutletMenuAvailability::getOutletId, outlet.getId())
                            .eq(OutletMenuAvailability::getMenuItemId, menuItem.getId()));
            if (avail != null && !Boolean.TRUE.equals(avail.getIsAvailable())) {
                throw ApiException.conflict(ErrorCode.ITEM_UNAVAILABLE,
                        "Item is currently 86'd (unavailable) at this outlet: " + menuItem.getName());
            }
            MenuCategory category = menuCategoryMapper.selectById(menuItem.getCategoryId());
            String station = category != null ? category.getStation() : "bar";

            BigDecimal unitPrice = (avail != null && avail.getPriceOverride() != null)
                    ? MoneyUtils.scaleMoney(avail.getPriceOverride())
                    : MoneyUtils.scaleMoney(menuItem.getBasePrice());
            unitPriceByMenuItem.put(menuItem.getId(), unitPrice);

            UUID orderItemId = UUID.randomUUID();
            BigDecimal modifierTotal = MoneyUtils.zeroMoney();
            List<OrderItemModifier> modSnapshots = new ArrayList<>();

            if (line.modifierOptionIds() != null && !line.modifierOptionIds().isEmpty()) {
                Set<UUID> allowedIds = modifierLinkMapper.selectList(new LambdaQueryWrapper<MenuItemModifierLink>()
                                .eq(MenuItemModifierLink::getMenuItemId, menuItem.getId()))
                        .stream()
                        .map(MenuItemModifierLink::getModifierOptionId)
                        .collect(Collectors.toSet());

                for (UUID modId : line.modifierOptionIds()) {
                    if (!allowedIds.contains(modId)) {
                        throw ApiException.badRequest(ErrorCode.INVALID_MODIFIER,
                                "Modifier " + modId + " is not valid for item " + menuItem.getName());
                    }
                    ModifierOption mod = modifierOptionMapper.selectById(modId);
                    if (mod == null || !Boolean.TRUE.equals(mod.getIsActive())) {
                        throw ApiException.badRequest(ErrorCode.INVALID_MODIFIER, "Modifier inactive: " + modId);
                    }
                    BigDecimal delta = MoneyUtils.scaleMoney(mod.getPriceDelta());
                    modifierTotal = modifierTotal.add(delta);

                    OrderItemModifier snap = new OrderItemModifier();
                    snap.setId(UUID.randomUUID());
                    snap.setOrderItemId(orderItemId);
                    snap.setModifierOptionId(mod.getId());
                    snap.setGroupName(mod.getGroupName());
                    snap.setModifierName(mod.getName());
                    snap.setPriceDelta(delta);
                    modSnapshots.add(snap);
                }
            }

            BigDecimal qty = BigDecimal.valueOf(line.qty());
            BigDecimal lineTotal = MoneyUtils.scaleMoney(unitPrice.add(modifierTotal).multiply(qty));
            subtotal = subtotal.add(lineTotal);

            OrderItem item = new OrderItem();
            item.setId(orderItemId);
            item.setOrderId(orderId);
            item.setMenuItemId(menuItem.getId());
            item.setItemName(menuItem.getName());
            item.setStation(station);
            item.setKdsStatus("queued");
            item.setQty(line.qty());
            item.setUnitPrice(unitPrice);
            item.setModifierTotal(modifierTotal);
            item.setLineTotal(lineTotal);
            item.setNotes(line.notes());
            item.setCreatedAt(now);
            item.setUpdatedAt(now);
            details.add(new OrderItemDetail(item, modSnapshots));
        }

        CustomerCoupon coupon = null;
        BigDecimal discount = MoneyUtils.zeroMoney();
        if (couponCode != null && !couponCode.isBlank()) {
            coupon = couponMapper.selectByCodeForUpdate(couponCode.trim().toUpperCase());
            if (coupon == null) {
                throw ApiException.badRequest(ErrorCode.INVALID_COUPON, "Coupon code not found");
            }
            if (!"available".equals(coupon.getStatus())) {
                throw ApiException.conflict(ErrorCode.INVALID_COUPON, "Coupon is not available: " + coupon.getStatus());
            }
            if (coupon.getExpiresAt().isBefore(now)) {
                throw ApiException.conflict(ErrorCode.INVALID_COUPON, "Coupon has expired");
            }
            if (customerId != null && !customerId.equals(coupon.getCustomerId())) {
                throw ApiException.forbidden(ErrorCode.INVALID_COUPON, "Coupon belongs to a different customer");
            }

            if ("discount_coupon".equals(coupon.getRewardType())) {
                if ("percent".equals(coupon.getDiscountType()) && coupon.getDiscountValue() != null) {
                    discount = subtotal.multiply(coupon.getDiscountValue())
                            .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                } else if (coupon.getDiscountValue() != null) {
                    discount = MoneyUtils.scaleMoney(coupon.getDiscountValue());
                }
            } else if ("free_item".equals(coupon.getRewardType()) && coupon.getFreeMenuItemId() != null) {
                BigDecimal freePrice = unitPriceByMenuItem.get(coupon.getFreeMenuItemId());
                if (freePrice == null) {
                    throw ApiException.badRequest(ErrorCode.COUPON_ITEM_NOT_IN_ORDER,
                            "Order must include the free item required by this coupon");
                }
                discount = freePrice;
            }
            if (discount.compareTo(subtotal) > 0) {
                discount = subtotal;
            }
        }

        BigDecimal taxableBase = MoneyUtils.scaleMoney(subtotal.subtract(discount));
        BigDecimal tax = MoneyUtils.scaleMoney(taxableBase.multiply(outlet.getTaxRate()));
        BigDecimal total = MoneyUtils.scaleMoney(taxableBase.add(tax));

        return new PricedOrder(details, subtotal, discount, tax, total,
                coupon != null ? coupon.getId() : null, coupon);
    }

    private void releaseCoupon(UUID couponId, OffsetDateTime now) {
        CustomerCoupon coupon = couponMapper.selectByIdForUpdate(couponId);
        if (coupon != null && "used".equals(coupon.getStatus())) {
            coupon.setStatus("available");
            coupon.setRedeemedOrderId(null);
            coupon.setUsedAt(null);
            coupon.setUpdatedAt(now);
            couponMapper.updateById(coupon);
        }
    }

    private record PricedOrder(
            List<OrderItemDetail> details,
            BigDecimal subtotal,
            BigDecimal discount,
            BigDecimal tax,
            BigDecimal total,
            UUID appliedCouponId,
            CustomerCoupon coupon
    ) {}
}
