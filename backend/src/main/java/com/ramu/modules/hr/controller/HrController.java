package com.ramu.modules.hr.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.hr.dto.ShiftRequest;
import com.ramu.modules.hr.dto.StaffDto;
import com.ramu.modules.hr.dto.StaffRequest;
import com.ramu.modules.hr.entity.StaffShift;
import com.ramu.modules.hr.service.HrService;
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
@Tag(name = "HR & Shifts")
public class HrController {

    private final HrService hrService;

    @GetMapping("/api/v1/admin/staff")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List staff members")
    public ApiResponse<List<StaffDto>> listStaff(@RequestParam(required = false) UUID outletId) {
        return ApiResponse.ok(hrService.listStaff(outletId));
    }

    @PostMapping("/api/v1/admin/staff")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create staff member (hashes override PIN with BCrypt)")
    public ApiResponse<StaffDto> createStaff(@Valid @RequestBody StaffRequest req) {
        return ApiResponse.ok(hrService.createStaff(req));
    }

    @PutMapping("/api/v1/admin/staff/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update staff member")
    public ApiResponse<StaffDto> updateStaff(@PathVariable UUID id, @Valid @RequestBody StaffRequest req) {
        return ApiResponse.ok(hrService.updateStaff(id, req));
    }

    @GetMapping("/api/v1/admin/shifts")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List staff shifts")
    public ApiResponse<List<StaffShift>> listShifts(
            @RequestParam(required = false) UUID outletId,
            @RequestParam(required = false) UUID staffId
    ) {
        return ApiResponse.ok(hrService.listShifts(outletId, staffId));
    }

    @PostMapping("/api/v1/admin/shifts")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Schedule staff shift")
    public ApiResponse<StaffShift> createShift(@Valid @RequestBody ShiftRequest req) {
        return ApiResponse.ok(hrService.createShift(req));
    }

    @PutMapping("/api/v1/admin/shifts/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update scheduled shift")
    public ApiResponse<StaffShift> updateShift(@PathVariable UUID id, @Valid @RequestBody ShiftRequest req) {
        return ApiResponse.ok(hrService.updateShift(id, req));
    }

    @PostMapping("/api/v1/pos/shifts/{id}/clock-in")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Clock in for shift")
    public ApiResponse<StaffShift> clockIn(@PathVariable UUID id) {
        return ApiResponse.ok(hrService.clockIn(id));
    }

    @PostMapping("/api/v1/pos/shifts/{id}/clock-out")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Clock out of shift")
    public ApiResponse<StaffShift> clockOut(@PathVariable UUID id) {
        return ApiResponse.ok(hrService.clockOut(id));
    }
}
