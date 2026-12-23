package com.ramu.modules.menu.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.menu.dto.MenuRequests.*;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.service.MenuService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
@Tag(name = "Menu & Pricing (Admin)")
public class AdminMenuController {

    private final MenuService menuService;
    private final com.ramu.modules.menu.service.DailyStockService dailyStockService;

    @PutMapping("/outlets/{outletId}/menu-items/{itemId}/daily-cap")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Set how many portions are left to sell today")
    public ApiResponse<Void> setDailyCap(
            @PathVariable UUID outletId,
            @PathVariable UUID itemId,
            @Valid @RequestBody DailyCapRequest req
    ) {
        dailyStockService.setPortionsLeft(outletId, itemId, req.portionsLeft());
        return ApiResponse.ok(null);
    }

    @DeleteMapping("/outlets/{outletId}/menu-items/{itemId}/daily-cap")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Remove today's portion cap")
    public ApiResponse<Void> removeDailyCap(@PathVariable UUID outletId, @PathVariable UUID itemId) {
        dailyStockService.removeCap(outletId, itemId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/menu/categories")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create menu category")
    public ApiResponse<MenuCategory> createCategory(@Valid @RequestBody CategoryRequest req) {
        return ApiResponse.ok(menuService.createCategory(req));
    }

    @PutMapping("/menu/categories/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update menu category")
    public ApiResponse<MenuCategory> updateCategory(@PathVariable UUID id, @Valid @RequestBody CategoryRequest req) {
        return ApiResponse.ok(menuService.updateCategory(id, req));
    }

    @PostMapping("/menu/items")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create menu item")
    public ApiResponse<MenuItem> createItem(@Valid @RequestBody MenuItemRequest req) {
        return ApiResponse.ok(menuService.createItem(req));
    }

    @PutMapping("/menu/items/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update menu item")
    public ApiResponse<MenuItem> updateItem(@PathVariable UUID id, @Valid @RequestBody MenuItemRequest req) {
        return ApiResponse.ok(menuService.updateItem(id, req));
    }

    @PostMapping("/menu/modifiers")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create modifier option")
    public ApiResponse<ModifierOption> createModifier(@Valid @RequestBody ModifierOptionRequest req) {
        return ApiResponse.ok(menuService.createModifier(req));
    }

    @PutMapping("/menu/modifiers/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update modifier option")
    public ApiResponse<ModifierOption> updateModifier(@PathVariable UUID id, @Valid @RequestBody ModifierOptionRequest req) {
        return ApiResponse.ok(menuService.updateModifier(id, req));
    }

    @PostMapping("/menu/modifier-links")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Link modifier option to menu item")
    public ApiResponse<MenuItemModifierLink> linkModifier(@Valid @RequestBody ModifierLinkRequest req) {
        return ApiResponse.ok(menuService.linkModifier(req));
    }

    @PatchMapping("/outlets/{outletId}/menu-items/{itemId}/availability")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Toggle outlet-level 86 availability and price override")
    public ApiResponse<OutletMenuAvailability> updateAvailability(
            @PathVariable UUID outletId,
            @PathVariable UUID itemId,
            @Valid @RequestBody OutletAvailabilityRequest req
    ) {
        return ApiResponse.ok(menuService.upsertOutletAvailability(outletId, itemId, req));
    }
}
