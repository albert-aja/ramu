package com.ramu.modules.menu.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("menu_items")
public class MenuItem {

    @TableId
    private UUID id;

    private UUID categoryId;

    private String sku;

    private String name;

    private String description;

    private BigDecimal basePrice;

    private String imageStoragePath;

    private Boolean isActive;

    private Integer sortOrder;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
