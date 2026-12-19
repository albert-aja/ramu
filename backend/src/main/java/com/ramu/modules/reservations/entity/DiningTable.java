package com.ramu.modules.reservations.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("dining_tables")
public class DiningTable {

    @TableId
    private UUID id;

    private UUID outletId;

    private String tableCode;

    private Integer capacity;

    private String status;

    private String qrToken;

    private Boolean isActive;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
