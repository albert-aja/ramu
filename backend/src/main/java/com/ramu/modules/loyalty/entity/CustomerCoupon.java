package com.ramu.modules.loyalty.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("customer_coupons")
public class CustomerCoupon {

    @TableId
    private UUID id;

    private String code;

    private UUID customerId;

    private UUID rewardId;

    private String rewardType;

    private String discountType;

    private BigDecimal discountValue;

    private UUID freeMenuItemId;

    private String status;

    private UUID redeemedOrderId;

    private OffsetDateTime expiresAt;

    private OffsetDateTime usedAt;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
