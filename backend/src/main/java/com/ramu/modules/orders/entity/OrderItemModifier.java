package com.ramu.modules.orders.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.util.UUID;

@Data
@TableName("order_item_modifiers")
public class OrderItemModifier {

    @TableId
    private UUID id;

    private UUID orderItemId;

    private UUID modifierOptionId;

    private String groupName;

    private String modifierName;

    private BigDecimal priceDelta;
}
