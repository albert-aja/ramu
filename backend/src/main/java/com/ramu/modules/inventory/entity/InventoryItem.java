package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("inventory_items")
public class InventoryItem {

    @TableId
    private UUID id;

    private String sku;

    private String name;

    private String itemType;

    private String unit;

    private BigDecimal reorderPoint;

    private BigDecimal unitCost;

    private Boolean isActive;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
