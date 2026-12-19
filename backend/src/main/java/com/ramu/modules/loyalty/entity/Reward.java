package com.ramu.modules.loyalty.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.Version;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("rewards")
public class Reward {

    @TableId
    private UUID id;

    private String code;

    private String name;

    private String description;

    private String rewardType;

    private Long pointsCost;

    private String discountType;

    private BigDecimal discountValue;

    private UUID freeMenuItemId;

    private String imageStoragePath;

    private Integer stockLimit;

    private Integer stockRemaining;

    private Integer validDays;

    private Boolean isActive;

    @Version
    private Integer version;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
