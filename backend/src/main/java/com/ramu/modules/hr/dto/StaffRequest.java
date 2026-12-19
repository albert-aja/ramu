package com.ramu.modules.hr.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

public record StaffRequest(
        UUID authUserId,
        UUID outletId,
        @NotBlank @Size(max = 120) String fullName,
        @NotBlank @Email @Size(max = 160) String email,
        @Size(min = 4, max = 12) String pin,
        @NotBlank @Pattern(regexp = "owner|manager|cashier|waiter|barista|kitchen") String role,
        @NotBlank @Pattern(regexp = "hourly|monthly") String payType,
        @NotNull @DecimalMin("0.00") BigDecimal payRate,
        Boolean isActive,
        LocalDate hiredDate
) {}
