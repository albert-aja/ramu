package com.ramu.modules.finance.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public record PerformanceResponse(
        UUID outletId,
        LocalDate fromDate,
        LocalDate toDate,
        List<HourlySales> hourly,
        List<TopItem> topItems,
        List<StaffPerformance> staff
) {
    /** dayOfWeek is ISO (1 = Monday); day and hour are in the outlet's timezone. */
    public record HourlySales(Integer dayOfWeek, Integer hour, Long orderCount, BigDecimal salesAmount) {}

    /** salesAmount is the sum of line totals, before order discount and tax. */
    public record TopItem(UUID menuItemId, String itemName, Long qtySold, BigDecimal salesAmount) {}

    public record StaffPerformance(
            UUID staffId,
            String fullName,
            Long orderCount,
            BigDecimal salesAmount,
            BigDecimal hoursWorked,
            BigDecimal salesPerHour
    ) {}
}
