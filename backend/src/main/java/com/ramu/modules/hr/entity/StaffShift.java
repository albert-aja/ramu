package com.ramu.modules.hr.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("staff_shifts")
public class StaffShift {

    @TableId
    private UUID id;

    private UUID staffId;

    private UUID outletId;

    private OffsetDateTime scheduledStart;

    private OffsetDateTime scheduledEnd;

    private OffsetDateTime actualClockIn;

    private OffsetDateTime actualClockOut;

    private String status;

    private String notes;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
