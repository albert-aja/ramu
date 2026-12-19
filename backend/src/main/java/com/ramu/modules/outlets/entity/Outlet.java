package com.ramu.modules.outlets.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("outlets")
public class Outlet {

    @TableId
    private UUID id;

    private String code;

    private String name;

    private String address;

    private String timezone;

    private String currencyCode;

    private BigDecimal taxRate;

    private BigDecimal loyaltyEarnDivisor;

    private Boolean isActive;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
