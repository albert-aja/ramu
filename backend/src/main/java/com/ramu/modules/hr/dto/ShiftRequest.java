package com.ramu.modules.hr.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

import java.time.OffsetDateTime;
import java.util.UUID;

public record ShiftRequest(
        @NotNull UUID staffId,
        @NotNull UUID outletId,
        @NotNull OffsetDateTime scheduledStart,
        @NotNull OffsetDateTime scheduledEnd,
        @Pattern(regexp = "scheduled|clocked_in|completed|absent|cancelled") String status,
        String notes
) {}
