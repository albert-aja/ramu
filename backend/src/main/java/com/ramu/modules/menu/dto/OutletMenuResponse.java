package com.ramu.modules.menu.dto;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public record OutletMenuResponse(
        UUID outletId,
        List<CategoryView> categories
) {
    public record CategoryView(
            UUID id,
            String name,
            String station,
            Integer sortOrder,
            List<ItemView> items
    ) {}

    public record ItemView(
            UUID id,
            String sku,
            String name,
            String description,
            BigDecimal basePrice,
            BigDecimal effectivePrice,
            Boolean isAvailable,
            String imageStoragePath,
            List<ModifierView> modifiers,
            /** Null when the item has no cap today. */
            Integer portionsLeft
    ) {}

    public record ModifierView(
            UUID id,
            String groupName,
            String name,
            BigDecimal priceDelta
    ) {}
}
