package com.ramu.modules.menu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Mapper
public interface DailyStockMapper {

    /** Atomically takes portions; null when there is no cap row or not enough left. */
    UUID reserve(@Param("outletId") UUID outletId, @Param("menuItemId") UUID menuItemId,
                 @Param("businessDate") LocalDate businessDate, @Param("qty") int qty);

    int countCaps(@Param("outletId") UUID outletId, @Param("menuItemId") UUID menuItemId,
                  @Param("businessDate") LocalDate businessDate);

    void release(@Param("id") UUID id, @Param("qty") int qty);

    void setPortionsLeft(@Param("outletId") UUID outletId, @Param("menuItemId") UUID menuItemId,
                         @Param("businessDate") LocalDate businessDate, @Param("portionsLeft") int portionsLeft);

    void deleteCap(@Param("outletId") UUID outletId, @Param("menuItemId") UUID menuItemId,
                   @Param("businessDate") LocalDate businessDate);

    /** Capped items of one outlet and day. */
    List<PortionsLeftRow> portionsLeft(@Param("outletId") UUID outletId,
                                           @Param("businessDate") LocalDate businessDate);
}
