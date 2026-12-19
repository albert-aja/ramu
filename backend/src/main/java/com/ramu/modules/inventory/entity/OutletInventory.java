package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.Version;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("outlet_inventory")
public class OutletInventory {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID inventoryItemId;

    private BigDecimal qtyOnHand;

    @Version
    private Integer version;

    private OffsetDateTime updatedAt;
}
