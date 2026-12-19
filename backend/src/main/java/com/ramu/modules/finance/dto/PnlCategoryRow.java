package com.ramu.modules.finance.dto;

import java.math.BigDecimal;

public record PnlCategoryRow(
        String entryType,
        String category,
        BigDecimal totalAmount
) {}
