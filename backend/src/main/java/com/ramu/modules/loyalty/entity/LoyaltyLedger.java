package com.ramu.modules.loyalty.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("loyalty_ledger")
public class LoyaltyLedger {

    @TableId
    private UUID id;

    private UUID customerId;

    private UUID outletId;

    private UUID orderId;

    private UUID rewardId;

    private String entryType;

    private Long pointsDelta;

    private Long balanceAfter;

    private String reason;

    private UUID actorStaffId;

    private OffsetDateTime createdAt;
}
