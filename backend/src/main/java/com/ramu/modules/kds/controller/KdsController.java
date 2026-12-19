package com.ramu.modules.kds.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.kds.service.KdsService;
import com.ramu.modules.kds.service.KdsService.KdsStatusUpdateResponse;
import com.ramu.modules.kds.service.KdsService.KdsTicketView;
import com.ramu.modules.kds.service.KdsService.PickupBoardResponse;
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
@Tag(name = "Kitchen & Bar Display (KDS)")
public class KdsController {

    private final KdsService kdsService;

    @GetMapping("/api/v1/public/outlets/{outletId}/pickup-board")
    @Operation(summary = "Public pickup status display board (no PII, no financial fields)")
    public ApiResponse<PickupBoardResponse> pickupBoard(
            @PathVariable UUID outletId,
            @RequestParam(required = false) String fulfillmentType
    ) {
        return ApiResponse.ok(kdsService.getPickupBoard(outletId, fulfillmentType));
    }

    @GetMapping("/api/v1/kds/outlets/{outletId}/queue")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Fetch active KDS ticket queue for an outlet (optional station filter)")
    public ApiResponse<List<KdsTicketView>> queue(
            @PathVariable UUID outletId,
            @RequestParam(required = false) String station
    ) {
        return ApiResponse.ok(kdsService.getActiveQueue(outletId, station));
    }

    @PatchMapping("/api/v1/kds/items/{orderItemId}/status")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Advance item prep status (queued -> preparing -> ready -> served) with order roll-up")
    public ApiResponse<KdsStatusUpdateResponse> updateStatus(
            @PathVariable UUID orderItemId,
            @Valid @RequestBody UpdateItemStatusRequest req
    ) {
        return ApiResponse.ok(kdsService.advanceItemStatus(orderItemId, req.kdsStatus()));
    }

    public record UpdateItemStatusRequest(
            @NotBlank @Pattern(regexp = "queued|preparing|ready|served") String kdsStatus
    ) {}
}
