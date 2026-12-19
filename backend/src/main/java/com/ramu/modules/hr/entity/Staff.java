package com.ramu.modules.hr.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("staff")
public class Staff {

    @TableId
    private UUID id;

    private UUID authUserId;

    private UUID outletId;

    private String fullName;

    private String email;

    private String pinHash;

    private String role;

    private String payType;

    private BigDecimal payRate;

    private Boolean isActive;

    private LocalDate hiredDate;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
