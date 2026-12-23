package com.ramu.modules.inventory.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.inventory.entity.OutletInventory;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.UUID;

@Mapper
public interface OutletInventoryMapper extends BaseMapper<OutletInventory> {

    void insertIfAbsent(OutletInventory stock);

    OutletInventory selectForUpdate(
            @Param("outletId") UUID outletId,
            @Param("inventoryItemId") UUID inventoryItemId
    );
}
