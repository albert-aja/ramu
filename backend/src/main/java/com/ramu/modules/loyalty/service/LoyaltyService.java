package com.ramu.modules.loyalty.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.common.MoneyUtils;
import com.ramu.common.PageResponse;
import com.ramu.modules.audit.service.AuditService;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.service.ManagerPinService;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.CustomerCoupon;
import com.ramu.modules.loyalty.entity.LoyaltyLedger;
import com.ramu.modules.loyalty.entity.Reward;
import com.ramu.modules.loyalty.mapper.CustomerCouponMapper;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.loyalty.mapper.LoyaltyLedgerMapper;
import com.ramu.modules.loyalty.mapper.RewardMapper;
import jakarta.validation.constraints.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.security.SecureRandom;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.*;

@Service
@RequiredArgsConstructor
public class LoyaltyService {

    private static final String COUPON_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final CustomerMapper customerMapper;
    private final LoyaltyLedgerMapper ledgerMapper;
    private final RewardMapper rewardMapper;
    private final CustomerCouponMapper couponMapper;
    private final ManagerPinService managerPinService;
    private final AuditService auditService;

    public List<Reward> listActiveRewards() {
        return rewardMapper.selectList(new LambdaQueryWrapper<Reward>()
                .eq(Reward::getIsActive, true)
                .orderByAsc(Reward::getPointsCost));
    }

    public List<Reward> listAllRewards() {
        return rewardMapper.selectList(new LambdaQueryWrapper<Reward>().orderByAsc(Reward::getName));
    }

    public Reward createReward(RewardRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Reward r = new Reward();
        r.setId(UUID.randomUUID());
        applyReward(r, req);
        r.setStockRemaining(req.stockLimit());
        r.setVersion(0);
        r.setCreatedAt(now);
        r.setUpdatedAt(now);
        rewardMapper.insert(r);
        return r;
    }

    public Reward updateReward(UUID id, RewardRequest req) {
        Reward r = rewardMapper.selectById(id);
        if (r == null) {
            throw ApiException.notFound("Reward not found: " + id);
        }
        applyReward(r, req);
        if (req.stockRemaining() != null) {
            r.setStockRemaining(req.stockRemaining());
        }
        r.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        rewardMapper.updateById(r);
        return r;
    }

    public Map<String, Object> getCustomerLoyalty(UUID customerId, int page, int size) {
        Customer customer = customerMapper.selectById(customerId);
        if (customer == null) {
            throw ApiException.notFound("Customer not found: " + customerId);
        }
        IPage<LoyaltyLedger> ledgerPage = ledgerMapper.selectPage(
                new Page<>(page, size),
                new LambdaQueryWrapper<LoyaltyLedger>()
                        .eq(LoyaltyLedger::getCustomerId, customerId)
                        .orderByDesc(LoyaltyLedger::getCreatedAt)
        );
        List<CustomerCoupon> coupons = couponMapper.selectList(new LambdaQueryWrapper<CustomerCoupon>()
                .eq(CustomerCoupon::getCustomerId, customerId)
                .orderByDesc(CustomerCoupon::getCreatedAt));
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("customerId", customer.getId());
        res.put("pointsBalance", customer.getPointsBalance());
        res.put("ledger", PageResponse.from(ledgerPage));
        res.put("coupons", coupons);
        return res;
    }

    /**
     * Atomically redeems a reward.
     * Lock ordering is strictly customer -> reward using SELECT ... FOR UPDATE to prevent
     * both race-condition double-spend and deadlocks.
     */
    @Transactional
    public CustomerCoupon redeemReward(UUID customerId, UUID rewardId) {
        Customer customer = customerMapper.selectByIdForUpdate(customerId);
        if (customer == null) {
            throw ApiException.notFound("Customer not found: " + customerId);
        }
        Reward reward = rewardMapper.selectByIdForUpdate(rewardId);
        if (reward == null || !Boolean.TRUE.equals(reward.getIsActive())) {
            throw ApiException.notFound("Active reward not found: " + rewardId);
        }
        if (customer.getPointsBalance() < reward.getPointsCost()) {
            throw ApiException.conflict(ErrorCode.INSUFFICIENT_POINTS, "Insufficient loyalty points");
        }
        if (reward.getStockRemaining() != null && reward.getStockRemaining() <= 0) {
            throw ApiException.conflict(ErrorCode.REWARD_OUT_OF_STOCK, "Reward is out of stock");
        }

        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        long newBalance = customer.getPointsBalance() - reward.getPointsCost();
        customer.setPointsBalance(newBalance);
        customer.setUpdatedAt(now);
        customerMapper.updateById(customer);

        if (reward.getStockRemaining() != null) {
            reward.setStockRemaining(reward.getStockRemaining() - 1);
            reward.setUpdatedAt(now);
            rewardMapper.updateById(reward);
        }

        LoyaltyLedger ledger = new LoyaltyLedger();
        ledger.setId(UUID.randomUUID());
        ledger.setCustomerId(customerId);
        ledger.setRewardId(rewardId);
        ledger.setEntryType("redeem");
        ledger.setPointsDelta(-reward.getPointsCost());
        ledger.setBalanceAfter(newBalance);
        ledger.setReason("Redeemed reward: " + reward.getName());
        ledger.setCreatedAt(now);
        ledgerMapper.insert(ledger);

        CustomerCoupon coupon = new CustomerCoupon();
        coupon.setId(UUID.randomUUID());
        coupon.setCode(generateCouponCode());
        coupon.setCustomerId(customerId);
        coupon.setRewardId(rewardId);
        coupon.setRewardType(reward.getRewardType());
        coupon.setDiscountType(reward.getDiscountType());
        coupon.setDiscountValue(reward.getDiscountValue());
        coupon.setFreeMenuItemId(reward.getFreeMenuItemId());
        coupon.setStatus("available");
        coupon.setExpiresAt(now.plusDays(reward.getValidDays()));
        coupon.setCreatedAt(now);
        coupon.setUpdatedAt(now);
        couponMapper.insert(coupon);
        return coupon;
    }

    @Transactional
    public long creditOrderPoints(UUID customerId, UUID outletId, UUID orderId,
                                  BigDecimal totalAmount, BigDecimal earnDivisor) {
        if (customerId == null || totalAmount == null || earnDivisor == null
                || earnDivisor.compareTo(BigDecimal.ZERO) <= 0) {
            return 0L;
        }
        long earned = totalAmount.divide(earnDivisor, 0, RoundingMode.FLOOR).longValue();
        if (earned <= 0) {
            return 0L;
        }
        Customer customer = customerMapper.selectByIdForUpdate(customerId);
        if (customer == null) {
            return 0L;
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        long newBalance = customer.getPointsBalance() + earned;
        customer.setPointsBalance(newBalance);
        customer.setUpdatedAt(now);
        customerMapper.updateById(customer);

        LoyaltyLedger ledger = new LoyaltyLedger();
        ledger.setId(UUID.randomUUID());
        ledger.setCustomerId(customerId);
        ledger.setOutletId(outletId);
        ledger.setOrderId(orderId);
        ledger.setEntryType("earn");
        ledger.setPointsDelta(earned);
        ledger.setBalanceAfter(newBalance);
        ledger.setReason("Points earned on order");
        ledger.setCreatedAt(now);
        ledgerMapper.insert(ledger);
        return earned;
    }

    @Transactional
    public Customer manualAdjustPoints(AdjustPointsRequest req) {
        Staff approver = managerPinService.verifyPin(req.outletId(), req.managerPin());
        Customer customer = customerMapper.selectByIdForUpdate(req.customerId());
        if (customer == null) {
            throw ApiException.notFound("Customer not found: " + req.customerId());
        }
        long newBalance = customer.getPointsBalance() + req.pointsDelta();
        if (newBalance < 0) {
            throw ApiException.conflict(ErrorCode.INSUFFICIENT_POINTS, "Adjustment would make points negative");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        customer.setPointsBalance(newBalance);
        customer.setUpdatedAt(now);
        customerMapper.updateById(customer);

        LoyaltyLedger ledger = new LoyaltyLedger();
        ledger.setId(UUID.randomUUID());
        ledger.setCustomerId(req.customerId());
        ledger.setOutletId(req.outletId());
        ledger.setEntryType("adjust");
        ledger.setPointsDelta(req.pointsDelta());
        ledger.setBalanceAfter(newBalance);
        ledger.setReason(req.reason());
        ledger.setActorStaffId(approver.getId());
        ledger.setCreatedAt(now);
        ledgerMapper.insert(ledger);

        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("customerId", req.customerId().toString());
        payload.put("pointsDelta", req.pointsDelta());
        payload.put("balanceAfter", newBalance);
        payload.put("reason", req.reason());
        auditService.record(approver.getId(), req.outletId(), "LOYALTY_MANUAL_ADJUST",
                "customer", req.customerId(), payload);
        return customer;
    }

    private void applyReward(Reward r, RewardRequest req) {
        r.setCode(req.code().trim().toUpperCase());
        r.setName(req.name().trim());
        r.setDescription(req.description());
        r.setRewardType(req.rewardType());
        r.setPointsCost(req.pointsCost());
        r.setDiscountType(req.discountType());
        r.setDiscountValue(req.discountValue() != null ? MoneyUtils.scaleMoney(req.discountValue()) : null);
        r.setFreeMenuItemId(req.freeMenuItemId());
        r.setImageStoragePath(req.imageStoragePath());
        r.setStockLimit(req.stockLimit());
        r.setValidDays(req.validDays() != null ? req.validDays() : 30);
        r.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
    }

    private String generateCouponCode() {
        StringBuilder sb = new StringBuilder("RMU-");
        for (int i = 0; i < 8; i++) {
            sb.append(COUPON_ALPHABET.charAt(RANDOM.nextInt(COUPON_ALPHABET.length())));
        }
        return sb.toString();
    }

    public record RewardRequest(
            @NotBlank @Size(max = 40) String code,
            @NotBlank @Size(max = 140) String name,
            String description,
            @NotBlank @Pattern(regexp = "discount_coupon|free_item|merch") String rewardType,
            @NotNull @Min(1) Long pointsCost,
            @Pattern(regexp = "fixed|percent") String discountType,
            @DecimalMin("0.00") BigDecimal discountValue,
            UUID freeMenuItemId,
            String imageStoragePath,
            @Min(0) Integer stockLimit,
            @Min(0) Integer stockRemaining,
            @Min(1) Integer validDays,
            Boolean isActive
    ) {}

    public record AdjustPointsRequest(
            @NotNull UUID customerId,
            UUID outletId,
            @NotNull Long pointsDelta,
            @NotBlank String reason,
            @NotBlank String managerPin
    ) {}
}
