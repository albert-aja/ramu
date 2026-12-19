package com.ramu.modules.payments.controller;

import com.ramu.common.ApiResponse;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.payments.entity.CashSession;
import com.ramu.modules.payments.entity.Payment;
import com.ramu.modules.payments.service.CashSessionService;
import com.ramu.modules.payments.service.CashSessionService.CloseCashSessionRequest;
import com.ramu.modules.payments.service.CashSessionService.OpenCashSessionRequest;
import com.ramu.modules.payments.service.PaymentService;
import com.ramu.modules.payments.service.PaymentService.CapturePaymentRequest;
import com.ramu.modules.payments.service.PaymentService.PaymentCaptureResponse;
import com.ramu.modules.payments.service.PaymentService.RefundRequest;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/pos")
@RequiredArgsConstructor
@Tag(name = "Payments & Cash Drawer")
public class PaymentController {

    private final CashSessionService cashSessionService;
    private final PaymentService paymentService;

    @PostMapping("/cash-sessions/open")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Open POS cash drawer session")
    public ApiResponse<CashSession> openSession(@Valid @RequestBody OpenCashSessionRequest req) {
        return ApiResponse.ok(cashSessionService.openSession(req, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/cash-sessions/{sessionId}/close")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Close POS cash drawer session with reconciliation variance")
    public ApiResponse<CashSession> closeSession(
            @PathVariable UUID sessionId,
            @Valid @RequestBody CloseCashSessionRequest req
    ) {
        return ApiResponse.ok(cashSessionService.closeSession(sessionId, req, SecurityUtils.currentPrincipal().staffId()));
    }

    @GetMapping("/cash-sessions/active")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Get current staff member active cash session for an outlet")
    public ApiResponse<CashSession> activeSession(@RequestParam UUID outletId) {
        return ApiResponse.ok(cashSessionService.getActiveSession(outletId, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/orders/{orderId}/payments/capture")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Atomically capture split/single payment (credits points, deducts BOM, posts finance, queues KDS)")
    public ApiResponse<PaymentCaptureResponse> capture(
            @PathVariable UUID orderId,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody CapturePaymentRequest req
    ) {
        return ApiResponse.ok(paymentService.capturePayment(
                orderId, idempotencyKey, req, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/payments/{paymentId}/refund")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Refund a payment (requires manager PIN + writes audit log)")
    public ApiResponse<Payment> refund(
            @PathVariable UUID paymentId,
            @Valid @RequestBody RefundRequest req
    ) {
        return ApiResponse.ok(paymentService.refundPayment(paymentId, req));
    }
}
