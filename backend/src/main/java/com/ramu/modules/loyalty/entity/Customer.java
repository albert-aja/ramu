package com.ramu.modules.loyalty.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.Version;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("customers")
public class Customer {

    @TableId
    private UUID id;

    private UUID authUserId;

    private String fullName;

    private String phone;

    private String email;

    private Long pointsBalance;

    @Version
    private Integer version;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
