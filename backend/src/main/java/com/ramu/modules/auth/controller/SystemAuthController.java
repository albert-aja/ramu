package com.ramu.modules.auth.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiResponse;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.audit.service.AuditService;
import com.ramu.modules.hr.dto.StaffDto;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.hr.service.ManagerPinService;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "System & Auth")
public class SystemAuthController {

    private final StaffMapper staffMapper;
    private final CustomerMapper customerMapper;
    private final ManagerPinService managerPinService;
    private final AuditService auditService;

    @GetMapping("/health")
    @Operation(summary = "API health check")
    public ApiResponse<Map<String, Object>> health() {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", "UP");
        body.put("service", "ramu-api");
        body.put("timestamp", OffsetDateTime.now(ZoneOffset.UTC));
        return ApiResponse.ok(body);
    }

    @GetMapping("/me")
    @Operation(summary = "Resolve authenticated Supabase user to staff or customer profile (auto-creates customer)")
    public ApiResponse<Map<String, Object>> me() {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("authUserId", principal.authUserId());

        if (principal.isStaff()) {
            Staff staff = staffMapper.selectById(principal.staffId());
            body.put("actorType", "staff");
            body.put("staff", StaffDto.from(staff));
            return ApiResponse.ok(body);
        }

        Customer customer;
        if (principal.isCustomer()) {
            customer = customerMapper.selectById(principal.customerId());
        } else {
            customer = customerMapper.selectOne(new LambdaQueryWrapper<Customer>()
                    .eq(Customer::getAuthUserId, principal.authUserId()));
            if (customer == null) {
                OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
                customer = new Customer();
                customer.setId(UUID.randomUUID());
                customer.setAuthUserId(principal.authUserId());
                customer.setEmail(principal.email());
                customer.setFullName(principal.email() != null ? principal.email().split("@")[0] : "Ramu Member");
                customer.setPointsBalance(0L);
                customer.setVersion(0);
                customer.setCreatedAt(now);
                customer.setUpdatedAt(now);
                customerMapper.insert(customer);
            }
        }
        body.put("actorType", "customer");
        body.put("customer", customer);
        return ApiResponse.ok(body);
    }

    @PostMapping("/auth/verify-manager-pin")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Verify BCrypt-hashed manager/owner override PIN")
    public ApiResponse<Map<String, Object>> verifyManagerPin(@Valid @RequestBody VerifyPinRequest request) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        UUID targetOutletId = request.outletId() != null ? request.outletId() : principal.outletId();
        Staff approver = managerPinService.verifyPin(targetOutletId, request.pin());
        auditService.record(
                approver.getId(),
                targetOutletId,
                "MANAGER_PIN_VERIFIED",
                "staff",
                approver.getId(),
                Map.of("requestedByStaffId", principal.staffId().toString())
        );
        return ApiResponse.ok(Map.of(
                "verified", true,
                "approverStaffId", approver.getId(),
                "approverName", approver.getFullName(),
                "approverRole", approver.getRole()
        ));
    }

    public record VerifyPinRequest(UUID outletId, @NotBlank String pin) {}
}
