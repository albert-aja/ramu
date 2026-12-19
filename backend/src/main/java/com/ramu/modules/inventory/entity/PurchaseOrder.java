package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("purchase_orders")
public class PurchaseOrder {

    @TableId
    private UUID id;

    private String poNumber;

    private UUID outletId;

    private UUID supplierId;

    private String status;

    private BigDecimal totalCost;

    private String notes;

    private OffsetDateTime orderedAt;

    private OffsetDateTime receivedAt;

    private UUID createdByStaffId;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
