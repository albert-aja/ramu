package com.ramu.modules.orders.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ApiResponse;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.orders.dto.OrderDtos.CreateOrderRequest;
import com.ramu.modules.orders.dto.OrderDtos.OrderDetailResponse;
import com.ramu.modules.orders.dto.OrderDtos.OrderLineRequest;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.service.OutletService;
import com.ramu.modules.reservations.entity.DiningTable;
import com.ramu.modules.reservations.mapper.DiningTableMapper;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/public")
@RequiredArgsConstructor
@Tag(name = "Table QR Ordering")
public class TableQrController {

    private final DiningTableMapper diningTableMapper;
    private final OutletService outletService;
    private final OrderService orderService;

    @GetMapping("/tables/qr/{qrToken}")
    @Operation(summary = "Resolve outlet and dining table context from a table QR token")
    public ApiResponse<TableQrContextResponse> resolveQr(@PathVariable String qrToken) {
        DiningTable table = requireActiveTable(qrToken);
        Outlet outlet = outletService.getById(table.getOutletId());
        if (!Boolean.TRUE.equals(outlet.getIsActive())) {
            throw ApiException.notFound("Outlet is inactive for table QR: " + qrToken);
        }
        return ApiResponse.ok(new TableQrContextResponse(outlet, table));
    }

    @PostMapping("/table-qr/{qrToken}/orders")
    @Operation(summary = "Create dine-in order directly from table QR token (supports guest or authenticated customer)")
    public ApiResponse<OrderDetailResponse> createTableQrOrder(
            @PathVariable String qrToken,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody TableQrOrderRequest req
    ) {
        DiningTable table = requireActiveTable(qrToken);
        Outlet outlet = outletService.getById(table.getOutletId());
        if (!Boolean.TRUE.equals(outlet.getIsActive())) {
            throw ApiException.notFound("Outlet is inactive for table QR: " + qrToken);
        }

        RamuPrincipal principal = SecurityUtils.currentPrincipalOrNull();
        UUID customerId = (principal != null && principal.isCustomer()) ? principal.customerId() : null;

        CreateOrderRequest orderReq = new CreateOrderRequest(
                outlet.getId(),
                "table_qr",
                "dine_in",
                customerId,
                table.getId(),
                req.couponCode(),
                req.notes(),
                req.items()
        );
        return ApiResponse.ok(orderService.createOrder(orderReq, idempotencyKey, customerId, null));
    }

    private DiningTable requireActiveTable(String qrToken) {
        if (qrToken == null || qrToken.isBlank()) {
            throw ApiException.notFound("Table QR token is required");
        }
        DiningTable table = diningTableMapper.selectOne(new LambdaQueryWrapper<DiningTable>()
                .eq(DiningTable::getQrToken, qrToken.trim())
                .eq(DiningTable::getIsActive, true));
        if (table == null) {
            throw ApiException.notFound("Active table not found for QR token: " + qrToken);
        }
        return table;
    }

    public record TableQrContextResponse(Outlet outlet, DiningTable table) {}

    public record TableQrOrderRequest(
            String couponCode,
            String notes,
            @NotEmpty @Valid List<OrderLineRequest> items
    ) {}
}
