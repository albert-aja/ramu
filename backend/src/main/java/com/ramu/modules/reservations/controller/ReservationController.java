package com.ramu.modules.reservations.controller;

import com.ramu.common.ApiResponse;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.reservations.entity.DiningTable;
import com.ramu.modules.reservations.entity.Reservation;
import com.ramu.modules.reservations.service.ReservationService;
import com.ramu.modules.reservations.service.ReservationService.ReservationRequest;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequiredArgsConstructor
@Tag(name = "Tables & Reservations")
public class ReservationController {

    private final ReservationService reservationService;

    @GetMapping("/api/v1/public/outlets/{outletId}/tables")
    @Operation(summary = "List active dining tables for an outlet")
    public ApiResponse<List<DiningTable>> tables(@PathVariable UUID outletId) {
        return ApiResponse.ok(reservationService.listOutletTables(outletId));
    }

    @PostMapping("/api/v1/customer/reservations")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Create a table reservation")
    public ApiResponse<Reservation> create(@Valid @RequestBody ReservationRequest req) {
        return ApiResponse.ok(reservationService.createReservation(SecurityUtils.currentPrincipal().customerId(), req));
    }

    @GetMapping("/api/v1/customer/reservations")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "List current customer reservations")
    public ApiResponse<List<Reservation>> myReservations() {
        return ApiResponse.ok(reservationService.listForCustomer(SecurityUtils.currentPrincipal().customerId()));
    }

    @GetMapping("/api/v1/pos/outlets/{outletId}/reservations")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "List outlet reservations for POS/host")
    public ApiResponse<List<Reservation>> outletReservations(@PathVariable UUID outletId) {
        return ApiResponse.ok(reservationService.listForOutlet(outletId));
    }

    @PatchMapping("/api/v1/pos/reservations/{id}/status")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Update reservation status")
    public ApiResponse<Reservation> updateStatus(@PathVariable UUID id, @Valid @RequestBody StatusUpdateRequest req) {
        return ApiResponse.ok(reservationService.updateStatus(id, req.status(), req.diningTableId()));
    }

    public record StatusUpdateRequest(
            @NotBlank @Pattern(regexp = "pending|confirmed|seated|cancelled|no_show") String status,
            UUID diningTableId
    ) {}
}
