package com.ramu.modules.menu.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("outlet_menu_availability")
public class OutletMenuAvailability {

    @TableId
    private UUID id;

    private UUID outletId;

    private UUID menuItemId;

    private Boolean isAvailable;

    private BigDecimal priceOverride;

    private OffsetDateTime updatedAt;
}
