package com.ramu.modules.payments.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("cash_sessions")
public class CashSession {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID openedByStaffId;

    private UUID closedByStaffId;

    private BigDecimal openingFloat;

    private BigDecimal expectedCash;

    private BigDecimal actualCash;

    private BigDecimal variance;

    private String status;

    private OffsetDateTime openedAt;

    private OffsetDateTime closedAt;

    private String notes;
}
