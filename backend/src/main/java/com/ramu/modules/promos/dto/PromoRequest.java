package com.ramu.modules.promos.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.OffsetDateTime;
import java.util.UUID;

public record PromoRequest(
        UUID outletId,
        @NotBlank @Size(max = 160) String title,
        @NotBlank String body,
        String imageStoragePath,
        @NotNull OffsetDateTime startsAt,
        OffsetDateTime endsAt,
        Boolean isActive
) {}
