package com.ramu.modules.orders.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.orders.entity.Order;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Mapper
public interface OrderMapper extends BaseMapper<Order> {

    Order selectByIdForUpdate(@Param("id") UUID id);

    Integer nextTicketNumber(
            @Param("outletId") UUID outletId,
            @Param("businessDate") LocalDate businessDate
    );

    List<UUID> selectStaleHoldingOrderIds(@Param("cutoff") OffsetDateTime cutoff);
}
