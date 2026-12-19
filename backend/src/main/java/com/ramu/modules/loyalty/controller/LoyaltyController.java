package com.ramu.modules.loyalty.controller;

import com.ramu.common.ApiException;
import com.ramu.common.ApiResponse;
import com.ramu.common.ErrorCode;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.CustomerCoupon;
import com.ramu.modules.loyalty.entity.Reward;
import com.ramu.modules.loyalty.service.LoyaltyService;
import com.ramu.modules.loyalty.service.LoyaltyService.AdjustPointsRequest;
import com.ramu.modules.loyalty.service.LoyaltyService.RewardRequest;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequiredArgsConstructor
@Tag(name = "Loyalty & Rewards")
public class LoyaltyController {

    private final LoyaltyService loyaltyService;

    @GetMapping("/api/v1/public/rewards")
    @Operation(summary = "List active rewards catalog")
    public ApiResponse<List<Reward>> listPublicRewards() {
        return ApiResponse.ok(loyaltyService.listActiveRewards());
    }

    @GetMapping("/api/v1/customer/loyalty")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Get current customer loyalty balance, ledger, and coupons")
    public ApiResponse<Map<String, Object>> myLoyalty(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        return ApiResponse.ok(loyaltyService.getCustomerLoyalty(principal.customerId(), page, size));
    }

    @PostMapping("/api/v1/customer/rewards/{rewardId}/redeem")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Atomically redeem reward points for a coupon/merch voucher")
    public ApiResponse<CustomerCoupon> redeem(@PathVariable UUID rewardId) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        if (principal.customerId() == null) {
            throw ApiException.forbidden(ErrorCode.FORBIDDEN, "Customer profile required");
        }
        return ApiResponse.ok(loyaltyService.redeemReward(principal.customerId(), rewardId));
    }

    @GetMapping("/api/v1/admin/rewards")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<List<Reward>> listAllRewards() {
        return ApiResponse.ok(loyaltyService.listAllRewards());
    }

    @PostMapping("/api/v1/admin/rewards")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<Reward> createReward(@Valid @RequestBody RewardRequest req) {
        return ApiResponse.ok(loyaltyService.createReward(req));
    }

    @PutMapping("/api/v1/admin/rewards/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<Reward> updateReward(@PathVariable UUID id, @Valid @RequestBody RewardRequest req) {
        return ApiResponse.ok(loyaltyService.updateReward(id, req));
    }

    @PostMapping("/api/v1/admin/loyalty/adjust")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Manual customer points adjustment (requires manager PIN + audit log)")
    public ApiResponse<Customer> manualAdjust(@Valid @RequestBody AdjustPointsRequest req) {
        return ApiResponse.ok(loyaltyService.manualAdjustPoints(req));
    }
}
