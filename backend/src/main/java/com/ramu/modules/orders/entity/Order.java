package com.ramu.modules.orders.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.Version;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("orders")
public class Order {

    @TableId
    private UUID id;

    private UUID outletId;

    private LocalDate businessDate;

    private Integer ticketNumber;

    private String displayCode;

    private UUID customerId;

    private UUID staffId;

    private UUID diningTableId;

    private UUID appliedCouponId;

    private String channel;

    private String fulfillmentType;

    private String status;

    private String currencyCode;

    private BigDecimal subtotalAmount;

    private BigDecimal discountAmount;

    private BigDecimal taxRate;

    private BigDecimal taxAmount;

    private BigDecimal totalAmount;

    private Long pointsEarned;

    private String notes;

    private String idempotencyKey;

    private OffsetDateTime paidAt;

    private OffsetDateTime cancelledAt;

    private String cancelReason;

    @Version
    private Integer version;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
