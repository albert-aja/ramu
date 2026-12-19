package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.util.UUID;

@Data
@TableName("stock_transfer_items")
public class StockTransferItem {

    @TableId
    private UUID id;

    private UUID stockTransferId;

    private UUID inventoryItemId;

    private BigDecimal qty;
}
