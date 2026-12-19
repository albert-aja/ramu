package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("stock_transfers")
public class StockTransfer {

    @TableId
    private UUID id;

    private String transferNumber;

    private UUID fromOutletId;

    private UUID toOutletId;

    private String status;

    private String notes;

    private OffsetDateTime shippedAt;

    private OffsetDateTime receivedAt;

    private UUID createdByStaffId;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
