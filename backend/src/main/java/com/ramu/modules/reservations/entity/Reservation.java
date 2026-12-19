package com.ramu.modules.reservations.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("reservations")
public class Reservation {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID customerId;

    private UUID diningTableId;

    private String guestName;

    private String guestPhone;

    private Integer partySize;

    private OffsetDateTime reservedFor;

    private String status;

    private String notes;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
