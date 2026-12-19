package com.ramu.modules.inventory.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("suppliers")
public class Supplier {

    @TableId
    private UUID id;

    private String name;

    private String contactName;

    private String phone;

    private String email;

    private String address;

    private Boolean isActive;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
