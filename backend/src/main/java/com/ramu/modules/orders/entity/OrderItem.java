package com.ramu.modules.orders.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("order_items")
public class OrderItem {

    @TableId
    private UUID id;

    private UUID orderId;

    private UUID menuItemId;

    /** Cap row this line took portions from; null when the item was uncapped. */
    private UUID dailyStockId;

    private String itemName;

    private String station;

    private String kdsStatus;

    private Integer qty;

    private BigDecimal unitPrice;

    private BigDecimal modifierTotal;

    private BigDecimal lineTotal;

    private String notes;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
