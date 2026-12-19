package com.ramu.modules.menu.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("modifier_options")
public class ModifierOption {

    @TableId
    private UUID id;

    private String groupName;

    private String name;

    private BigDecimal priceDelta;

    private Boolean isActive;

    private Integer sortOrder;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
