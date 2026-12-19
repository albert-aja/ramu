package com.ramu.modules.inventory.controller;

import com.ramu.common.ApiResponse;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.inventory.dto.InventoryRequests.*;
import com.ramu.modules.inventory.entity.*;
import com.ramu.modules.inventory.service.InventoryService;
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
@Tag(name = "Inventory, Recipes & Supply Chain")
public class InventoryController {

    private final InventoryService inventoryService;
    private final OutletService outletService;

    @GetMapping("/api/v1/admin/inventory-items")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List master inventory items")
    public ApiResponse<List<InventoryItem>> listItems() {
        return ApiResponse.ok(inventoryService.listItems());
    }

    @PostMapping("/api/v1/admin/inventory-items")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Create master inventory item")
    public ApiResponse<InventoryItem> createItem(@Valid @RequestBody InventoryItemRequest req) {
        return ApiResponse.ok(inventoryService.createItem(req));
    }

    @PutMapping("/api/v1/admin/inventory-items/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Update master inventory item")
    public ApiResponse<InventoryItem> updateItem(@PathVariable UUID id, @Valid @RequestBody InventoryItemRequest req) {
        return ApiResponse.ok(inventoryService.updateItem(id, req));
    }

    @GetMapping("/api/v1/admin/menu/recipes")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List recipe/BOM items")
    public ApiResponse<List<RecipeItem>> listRecipes(
            @RequestParam(required = false) UUID menuItemId,
            @RequestParam(required = false) UUID modifierOptionId
    ) {
        return ApiResponse.ok(inventoryService.listRecipes(menuItemId, modifierOptionId));
    }

    @PostMapping("/api/v1/admin/menu/recipes")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Add recipe/BOM item for menu item or modifier option")
    public ApiResponse<RecipeItem> createRecipe(@Valid @RequestBody RecipeItemRequest req) {
        return ApiResponse.ok(inventoryService.createRecipeItem(req));
    }

    @DeleteMapping("/api/v1/admin/menu/recipes/{id}")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Delete recipe/BOM item")
    public ApiResponse<Void> deleteRecipe(@PathVariable UUID id) {
        inventoryService.deleteRecipeItem(id);
        return ApiResponse.ok();
    }

    @GetMapping("/api/v1/admin/outlets/{outletId}/inventory")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Get per-outlet stock levels with low-stock indicator")
    public ApiResponse<List<OutletStockView>> getOutletStock(@PathVariable UUID outletId) {
        return ApiResponse.ok(inventoryService.getOutletStock(outletId));
    }

    @GetMapping("/api/v1/pos/inventory-items")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "List active inventory items for POS waste logging")
    public ApiResponse<List<InventoryItem>> listActiveItemsForPos() {
        return ApiResponse.ok(inventoryService.listItems().stream()
                .filter(item -> Boolean.TRUE.equals(item.getIsActive()))
                .toList());
    }

    @PostMapping("/api/v1/pos/inventory/waste")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Log inventory waste and post waste expense to finance ledger")
    public ApiResponse<InventoryMovement> logWaste(@Valid @RequestBody WasteRequest req) {
        UUID staffId = SecurityUtils.currentPrincipal().staffId();
        String currency = outletService.getById(req.outletId()).getCurrencyCode();
        return ApiResponse.ok(inventoryService.logWaste(req, staffId, currency));
    }

    @PostMapping("/api/v1/admin/inventory/adjustments")
    @PreAuthorize("hasRole('STAFF')")
    @Operation(summary = "Manual inventory adjustment (requires manager PIN + writes audit log)")
    public ApiResponse<OutletStockView> adjust(@Valid @RequestBody ManualAdjustmentRequest req) {
        return ApiResponse.ok(inventoryService.manualAdjustment(req));
    }

    @GetMapping("/api/v1/admin/suppliers")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<List<Supplier>> listSuppliers() {
        return ApiResponse.ok(inventoryService.listSuppliers());
    }

    @PostMapping("/api/v1/admin/suppliers")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<Supplier> createSupplier(@Valid @RequestBody SupplierRequest req) {
        return ApiResponse.ok(inventoryService.createSupplier(req));
    }

    @GetMapping("/api/v1/admin/purchase-orders")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List purchase orders (optional outlet filter)")
    public ApiResponse<List<PurchaseOrder>> listPos(@RequestParam(required = false) UUID outletId) {
        return ApiResponse.ok(inventoryService.listPurchaseOrders(outletId));
    }

    @PostMapping("/api/v1/admin/purchase-orders")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<PurchaseOrder> createPo(@Valid @RequestBody PurchaseOrderRequest req) {
        return ApiResponse.ok(inventoryService.createPurchaseOrder(req, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/api/v1/admin/purchase-orders/{id}/receive")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<PurchaseOrder> receivePo(@PathVariable UUID id) {
        UUID staffId = SecurityUtils.currentPrincipal().staffId();
        return ApiResponse.ok(inventoryService.receivePurchaseOrder(id, staffId, "IDR"));
    }

    @GetMapping("/api/v1/admin/stock-transfers")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "List inter-outlet stock transfers (optional outlet filter)")
    public ApiResponse<List<StockTransfer>> listTransfers(@RequestParam(required = false) UUID outletId) {
        return ApiResponse.ok(inventoryService.listStockTransfers(outletId));
    }

    @PostMapping("/api/v1/admin/stock-transfers")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<StockTransfer> createTransfer(@Valid @RequestBody StockTransferRequest req) {
        return ApiResponse.ok(inventoryService.createStockTransfer(req, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/api/v1/admin/stock-transfers/{id}/ship")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<StockTransfer> shipTransfer(@PathVariable UUID id) {
        return ApiResponse.ok(inventoryService.shipStockTransfer(id, SecurityUtils.currentPrincipal().staffId()));
    }

    @PostMapping("/api/v1/admin/stock-transfers/{id}/receive")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    public ApiResponse<StockTransfer> receiveTransfer(@PathVariable UUID id) {
        return ApiResponse.ok(inventoryService.receiveStockTransfer(id, SecurityUtils.currentPrincipal().staffId()));
    }
}
