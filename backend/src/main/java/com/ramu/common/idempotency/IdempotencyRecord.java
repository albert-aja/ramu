package com.ramu.common.idempotency;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.ramu.config.mybatis.PostgresJsonbTypeHandler;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.Map;
import java.util.UUID;

@Data
@TableName(value = "idempotency_records", autoResultMap = true)
public class IdempotencyRecord {

    @TableId
    private UUID id;

    private String scope;

    private String idempotencyKey;

    private Integer responseStatus;

    @TableField(typeHandler = PostgresJsonbTypeHandler.class)
    private Map<String, Object> responseBody;

    private OffsetDateTime createdAt;
}
