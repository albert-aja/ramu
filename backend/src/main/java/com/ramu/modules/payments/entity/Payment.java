package com.ramu.modules.payments.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("payments")
public class Payment {

    @TableId
    private UUID id;

    private UUID orderId;

    private UUID outletId;

    private UUID cashSessionId;

    private String method;

    private BigDecimal amount;

    private String status;

    private String externalRef;

    private String idempotencyKey;

    private UUID actorStaffId;

    private OffsetDateTime paidAt;

    private OffsetDateTime refundedAt;

    private String refundReason;

    private OffsetDateTime createdAt;
}
