package com.ramu.modules.kds.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.ramu.config.mybatis.PostgresJsonbTypeHandler;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.Map;
import java.util.UUID;

@Data
@TableName(value = "order_status_events", autoResultMap = true)
public class OrderStatusEvent {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID orderId;

    private UUID customerAuthUserId;

    private String displayCode;

    private String fulfillmentType;

    private String orderStatus;

    private String station;

    private String itemKdsStatus;

    private String eventType;

    @TableField(typeHandler = PostgresJsonbTypeHandler.class)
    private Map<String, Object> payload;

    private OffsetDateTime createdAt;
}
