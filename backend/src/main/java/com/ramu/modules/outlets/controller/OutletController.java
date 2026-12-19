package com.ramu.modules.outlets.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.outlets.dto.OutletRequest;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.service.OutletService;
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
@Tag(name = "Outlets")
public class OutletController {

    private final OutletService outletService;

    @GetMapping("/api/v1/public/outlets")
    @Operation(summary = "List active outlets")
    public ApiResponse<List<Outlet>> listPublic() {
        return ApiResponse.ok(outletService.listActive());
    }

    @GetMapping("/api/v1/public/outlets/{id}")
    @Operation(summary = "Get outlet details")
    public ApiResponse<Outlet> getPublic(@PathVariable UUID id) {
        return ApiResponse.ok(outletService.getById(id));
    }

    @GetMapping("/api/v1/admin/outlets")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List all outlets including inactive")
    public ApiResponse<List<Outlet>> listAll() {
        return ApiResponse.ok(outletService.listAll());
    }

    @PostMapping("/api/v1/admin/outlets")
    @PreAuthorize("hasRole('OWNER')")
    @Operation(summary = "Create outlet")
    public ApiResponse<Outlet> create(@Valid @RequestBody OutletRequest request) {
        return ApiResponse.ok(outletService.create(request));
    }

    @PutMapping("/api/v1/admin/outlets/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update outlet")
    public ApiResponse<Outlet> update(@PathVariable UUID id, @Valid @RequestBody OutletRequest request) {
        return ApiResponse.ok(outletService.update(id, request));
    }
}
