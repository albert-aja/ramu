package com.ramu.modules.finance.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public record PnlSummaryResponse(
        UUID outletId,
        LocalDate fromDate,
        LocalDate toDate,
        BigDecimal totalIncome,
        BigDecimal totalExpense,
        BigDecimal netProfit,
        List<PnlCategoryRow> breakdown
) {}
