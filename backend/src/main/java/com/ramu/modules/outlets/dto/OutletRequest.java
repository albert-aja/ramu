package com.ramu.modules.outlets.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;

public record OutletRequest(
        @NotBlank @Size(max = 32) String code,
        @NotBlank @Size(max = 120) String name,
        String address,
        @NotBlank @Size(max = 64) String timezone,
        @NotBlank @Size(min = 3, max = 3) String currencyCode,
        @NotNull @DecimalMin("0.00") @DecimalMax("1.00") BigDecimal taxRate,
        @NotNull @DecimalMin("0.01") BigDecimal loyaltyEarnDivisor,
        Boolean isActive
) {}
