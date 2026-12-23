package com.ramu.modules.finance.controller;

import com.ramu.common.ApiResponse;
import com.ramu.common.PageResponse;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.finance.dto.PerformanceResponse;
import com.ramu.modules.finance.dto.PnlSummaryResponse;
import com.ramu.modules.finance.entity.FinanceLedger;
import com.ramu.modules.finance.service.FinanceService;
import com.ramu.modules.finance.service.PerformanceService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/finance")
@RequiredArgsConstructor
@Tag(name = "Finance & P&L")
public class FinanceController {

    private final FinanceService financeService;
    private final PerformanceService performanceService;

    @GetMapping("/ledger")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Query finance ledger entries")
    public ApiResponse<PageResponse<FinanceLedger>> list(
            @RequestParam(required = false) UUID outletId,
            @RequestParam(required = false) String entryType,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        return ApiResponse.ok(financeService.listEntries(outletId, entryType, fromDate, toDate, page, size));
    }

    @PostMapping("/ledger")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Record manual income or expense ledger entry")
    public ApiResponse<FinanceLedger> create(@Valid @RequestBody LedgerEntryRequest req) {
        UUID staffId = SecurityUtils.currentPrincipal().staffId();
        return ApiResponse.ok(financeService.recordEntry(
                req.outletId(),
                req.entryType(),
                req.category(),
                req.amount(),
                req.currencyCode(),
                req.entryDate(),
                req.description(),
                "manual",
                null,
                staffId
        ));
    }

    @GetMapping("/pnl")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Get P&L summary by outlet and date range")
    public ApiResponse<PnlSummaryResponse> pnl(
            @RequestParam(required = false) UUID outletId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate
    ) {
        return ApiResponse.ok(financeService.getPnlSummary(outletId, fromDate, toDate));
    }

    @GetMapping("/performance")
    @PreAuthorize("hasAnyRole('OWNER', 'MANAGER')")
    @Operation(summary = "Hourly sales, top items and staff productivity for a date range")
    public ApiResponse<PerformanceResponse> performance(
            @RequestParam(required = false) UUID outletId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate
    ) {
        return ApiResponse.ok(performanceService.getPerformance(outletId, fromDate, toDate));
    }

    public record LedgerEntryRequest(
            @NotNull UUID outletId,
            @NotBlank @Pattern(regexp = "income|expense") String entryType,
            @NotBlank @Size(max = 40) String category,
            @NotNull @DecimalMin("0.01") BigDecimal amount,
            @Size(min = 3, max = 3) String currencyCode,
            LocalDate entryDate,
            String description
    ) {}
}
