package com.ramu.modules.promos.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.promos.dto.PromoRequest;
import com.ramu.modules.promos.entity.Promo;
import com.ramu.modules.promos.service.PromoService;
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
@Tag(name = "Promos")
public class PromoController {

    private final PromoService promoService;

    @GetMapping("/api/v1/public/promos")
    @Operation(summary = "List active promos (global + optional outlet filter)")
    public ApiResponse<List<Promo>> listPublic(@RequestParam(required = false) UUID outletId) {
        return ApiResponse.ok(promoService.listActive(outletId));
    }

    @GetMapping("/api/v1/admin/promos")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List all promos")
    public ApiResponse<List<Promo>> listAll() {
        return ApiResponse.ok(promoService.listAll());
    }

    @PostMapping("/api/v1/admin/promos")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create promo")
    public ApiResponse<Promo> create(@Valid @RequestBody PromoRequest request) {
        return ApiResponse.ok(promoService.create(request));
    }

    @PutMapping("/api/v1/admin/promos/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update promo")
    public ApiResponse<Promo> update(@PathVariable UUID id, @Valid @RequestBody PromoRequest request) {
        return ApiResponse.ok(promoService.update(id, request));
    }

    @DeleteMapping("/api/v1/admin/promos/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Delete promo")
    public ApiResponse<Void> delete(@PathVariable UUID id) {
        promoService.delete(id);
        return ApiResponse.ok();
    }
}
