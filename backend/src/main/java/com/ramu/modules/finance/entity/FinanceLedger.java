package com.ramu.modules.finance.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("finance_ledger")
public class FinanceLedger {

    @TableId
    private UUID id;

    private UUID outletId;

    private String entryType;

    private String category;

    private BigDecimal amount;

    private String currencyCode;

    private LocalDate entryDate;

    private String description;

    private String referenceType;

    private UUID referenceId;

    private UUID actorStaffId;

    private OffsetDateTime createdAt;
}
