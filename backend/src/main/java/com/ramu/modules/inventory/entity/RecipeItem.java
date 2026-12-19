package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("recipe_items")
public class RecipeItem {

    @TableId
    private UUID id;

    private UUID menuItemId;

    private UUID modifierOptionId;

    private UUID inventoryItemId;

    private BigDecimal qtyRequired;

    private OffsetDateTime createdAt;
}
