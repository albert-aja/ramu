package com.ramu.modules.inventory.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public class InventoryRequests {

    public record InventoryItemRequest(
            @NotBlank @Size(max = 40) String sku,
            @NotBlank @Size(max = 140) String name,
            @NotBlank @Pattern(regexp = "ingredient|packaging|merch") String itemType,
            @NotBlank @Pattern(regexp = "g|ml|pcs") String unit,
            @NotNull @DecimalMin("0.000") BigDecimal reorderPoint,
            @NotNull @DecimalMin("0.0000") BigDecimal unitCost,
            Boolean isActive
    ) {}

    public record RecipeItemRequest(
            UUID menuItemId,
            UUID modifierOptionId,
            @NotNull UUID inventoryItemId,
            @NotNull @DecimalMin("0.001") BigDecimal qtyRequired
    ) {}

    public record WasteRequest(
            @NotNull UUID outletId,
            @NotNull UUID inventoryItemId,
            @NotNull @DecimalMin("0.001") BigDecimal qty,
            @NotBlank String reason
    ) {}

    public record ManualAdjustmentRequest(
            @NotNull UUID outletId,
            @NotNull UUID inventoryItemId,
            @NotNull BigDecimal qtyDelta,
            @NotBlank String reason,
            @NotBlank String managerPin
    ) {}

    public record SupplierRequest(
            @NotBlank @Size(max = 140) String name,
            String contactName,
            String phone,
            @Email String email,
            String address,
            Boolean isActive
    ) {}

    public record PoLineRequest(
            @NotNull UUID inventoryItemId,
            @NotNull @DecimalMin("0.001") BigDecimal qtyOrdered,
            @NotNull @DecimalMin("0.0000") BigDecimal unitCost
    ) {}

    public record PurchaseOrderRequest(
            @NotNull UUID outletId,
            @NotNull UUID supplierId,
            String notes,
            @NotEmpty @Valid List<PoLineRequest> items
    ) {}

    public record TransferLineRequest(
            @NotNull UUID inventoryItemId,
            @NotNull @DecimalMin("0.001") BigDecimal qty
    ) {}

    public record StockTransferRequest(
            @NotNull UUID fromOutletId,
            @NotNull UUID toOutletId,
            String notes,
            @NotEmpty @Valid List<TransferLineRequest> items
    ) {}

    public record OutletStockView(
            UUID inventoryItemId,
            String sku,
            String name,
            String itemType,
            String unit,
            BigDecimal qtyOnHand,
            BigDecimal reorderPoint,
            boolean lowStock
    ) {}

    public record LowStockAlert(
            UUID inventoryItemId,
            String sku,
            String name,
            BigDecimal qtyAfter,
            BigDecimal reorderPoint
    ) {}
}
