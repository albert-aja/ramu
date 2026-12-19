package com.ramu.modules.orders.controller;

import com.ramu.common.ApiResponse;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.orders.dto.OrderDtos.*;
import com.ramu.modules.orders.entity.Order;
import com.ramu.modules.orders.service.OrderService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequiredArgsConstructor
@Tag(name = "Orders")
public class OrderController {

    private final OrderService orderService;

    @PostMapping("/api/v1/customer/orders")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Create customer mobile order (server-side pricing, supports Idempotency-Key)")
    public ApiResponse<OrderDetailResponse> createCustomerOrder(
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody CreateOrderRequest req
    ) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        return ApiResponse.ok(orderService.createOrder(req, idempotencyKey, principal.customerId(), null));
    }

    @GetMapping("/api/v1/customer/orders")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "List current customer orders")
    public ApiResponse<List<Order>> listCustomerOrders() {
        return ApiResponse.ok(orderService.listCustomerOrders(SecurityUtils.currentPrincipal().customerId()));
    }

    @GetMapping("/api/v1/customer/orders/{orderId}")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Get order detail")
    public ApiResponse<OrderDetailResponse> getCustomerOrder(@PathVariable UUID orderId) {
        return ApiResponse.ok(orderService.getOrderDetail(orderId));
    }

    @PostMapping("/api/v1/pos/orders")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Create POS/Waiter order (supports Idempotency-Key)")
    public ApiResponse<OrderDetailResponse> createPosOrder(
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody CreateOrderRequest req
    ) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        return ApiResponse.ok(orderService.createOrder(req, idempotencyKey, req.customerId(), principal.staffId()));
    }

    @PutMapping("/api/v1/pos/orders/{orderId}")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Modify unpaid POS order")
    public ApiResponse<OrderDetailResponse> modifyPosOrder(
            @PathVariable UUID orderId,
            @Valid @RequestBody ModifyOrderRequest req
    ) {
        return ApiResponse.ok(orderService.modifyOrder(orderId, req));
    }

    @GetMapping("/api/v1/pos/outlets/{outletId}/orders")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "List outlet orders for POS register (optional status filter, latest 100)")
    public ApiResponse<List<Order>> listPosOutletOrders(
            @PathVariable UUID outletId,
            @RequestParam(required = false) String status
    ) {
        return ApiResponse.ok(orderService.listOutletOrders(outletId, status));
    }

    @GetMapping("/api/v1/pos/orders/{orderId}")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Get POS order detail")
    public ApiResponse<OrderDetailResponse> getPosOrder(@PathVariable UUID orderId) {
        return ApiResponse.ok(orderService.getOrderDetail(orderId));
    }

    @PostMapping("/api/v1/pos/orders/{orderId}/void")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Void order (requires manager PIN + writes audit log)")
    public ApiResponse<Order> voidOrder(@PathVariable UUID orderId, @Valid @RequestBody VoidOrderRequest req) {
        return ApiResponse.ok(orderService.voidOrder(orderId, req));
    }
}
