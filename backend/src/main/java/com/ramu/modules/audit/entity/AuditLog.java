package com.ramu.modules.audit.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.ramu.config.mybatis.PostgresJsonbTypeHandler;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.Map;
import java.util.UUID;

@Data
@TableName(value = "audit_logs", autoResultMap = true)
public class AuditLog {

    @TableId
    private UUID id;

    private UUID actorStaffId;

    private UUID outletId;

    private String action;

    private String entityType;

    private UUID entityId;

    @TableField(typeHandler = PostgresJsonbTypeHandler.class)
    private Map<String, Object> payload;

    private OffsetDateTime createdAt;
}
