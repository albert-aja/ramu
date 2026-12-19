package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("inventory_movements")
public class InventoryMovement {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID inventoryItemId;

    private String movementType;

    private BigDecimal qtyDelta;

    private BigDecimal qtyAfter;

    private String referenceType;

    private UUID referenceId;

    private String reason;

    private UUID actorStaffId;

    private OffsetDateTime createdAt;
}
