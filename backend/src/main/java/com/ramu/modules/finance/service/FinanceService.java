package com.ramu.modules.finance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ramu.common.MoneyUtils;
import com.ramu.common.PageResponse;
import com.ramu.modules.finance.dto.PnlCategoryRow;
import com.ramu.modules.finance.dto.PnlSummaryResponse;
import com.ramu.modules.finance.entity.FinanceLedger;
import com.ramu.modules.finance.mapper.FinanceLedgerMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class FinanceService {

    private final FinanceLedgerMapper financeLedgerMapper;

    public FinanceLedger recordEntry(
            UUID outletId,
            String entryType,
            String category,
            BigDecimal amount,
            String currencyCode,
            LocalDate entryDate,
            String description,
            String referenceType,
            UUID referenceId,
            UUID actorStaffId
    ) {
        FinanceLedger entry = new FinanceLedger();
        entry.setId(UUID.randomUUID());
        entry.setOutletId(outletId);
        entry.setEntryType(entryType);
        entry.setCategory(category);
        entry.setAmount(MoneyUtils.scaleMoney(amount));
        entry.setCurrencyCode(currencyCode != null ? currencyCode : "IDR");
        entry.setEntryDate(entryDate != null ? entryDate : LocalDate.now(ZoneOffset.UTC));
        entry.setDescription(description);
        entry.setReferenceType(referenceType);
        entry.setReferenceId(referenceId);
        entry.setActorStaffId(actorStaffId);
        entry.setCreatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        financeLedgerMapper.insert(entry);
        return entry;
    }

    public PageResponse<FinanceLedger> listEntries(UUID outletId, String entryType, LocalDate fromDate, LocalDate toDate, int page, int size) {
        LambdaQueryWrapper<FinanceLedger> w = new LambdaQueryWrapper<FinanceLedger>()
                .eq(outletId != null, FinanceLedger::getOutletId, outletId)
                .eq(entryType != null && !entryType.isBlank(), FinanceLedger::getEntryType, entryType)
                .ge(fromDate != null, FinanceLedger::getEntryDate, fromDate)
                .le(toDate != null, FinanceLedger::getEntryDate, toDate)
                .orderByDesc(FinanceLedger::getEntryDate)
                .orderByDesc(FinanceLedger::getCreatedAt);
        IPage<FinanceLedger> result = financeLedgerMapper.selectPage(new Page<>(page, size), w);
        return PageResponse.from(result);
    }

    public PnlSummaryResponse getPnlSummary(UUID outletId, LocalDate fromDate, LocalDate toDate) {
        List<PnlCategoryRow> rows = financeLedgerMapper.summarizePnl(outletId, fromDate, toDate);
        BigDecimal income = MoneyUtils.zeroMoney();
        BigDecimal expense = MoneyUtils.zeroMoney();
        for (PnlCategoryRow row : rows) {
            BigDecimal amt = MoneyUtils.scaleMoney(row.totalAmount());
            if ("income".equals(row.entryType())) {
                income = income.add(amt);
            } else {
                expense = expense.add(amt);
            }
        }
        return new PnlSummaryResponse(outletId, fromDate, toDate, income, expense, income.subtract(expense), rows);
    }
}
