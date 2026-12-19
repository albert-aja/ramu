package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.util.UUID;

@Data
@TableName("purchase_order_items")
public class PurchaseOrderItem {

    @TableId
    private UUID id;

    private UUID purchaseOrderId;

    private UUID inventoryItemId;

    private BigDecimal qtyOrdered;

    private BigDecimal unitCost;

    private BigDecimal lineTotal;
}
