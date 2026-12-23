package com.ramu.modules.menu.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.util.UUID;

public class MenuRequests {

    public record DailyCapRequest(
            @jakarta.validation.constraints.NotNull
            @jakarta.validation.constraints.Min(0)
            @jakarta.validation.constraints.Max(9999)
            Integer portionsLeft
    ) {}

    public record CategoryRequest(
            @NotBlank @Size(max = 100) String name,
            @NotBlank @Pattern(regexp = "bar|kitchen|retail") String station,
            Integer sortOrder,
            Boolean isActive
    ) {}

    public record MenuItemRequest(
            @NotNull UUID categoryId,
            @NotBlank @Size(max = 40) String sku,
            @NotBlank @Size(max = 140) String name,
            String description,
            @NotNull @DecimalMin("0.00") BigDecimal basePrice,
            String imageStoragePath,
            Integer sortOrder,
            Boolean isActive
    ) {}

    public record ModifierOptionRequest(
            @NotBlank @Size(max = 60) String groupName,
            @NotBlank @Size(max = 100) String name,
            @NotNull BigDecimal priceDelta,
            Integer sortOrder,
            Boolean isActive
    ) {}

    public record ModifierLinkRequest(
            @NotNull UUID menuItemId,
            @NotNull UUID modifierOptionId
    ) {}

    public record OutletAvailabilityRequest(
            @NotNull Boolean isAvailable,
            @DecimalMin("0.00") BigDecimal priceOverride
    ) {}
}
