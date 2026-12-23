package com.ramu.modules.finance.mapper;

import com.ramu.modules.finance.dto.PerformanceResponse.HourlySales;
import com.ramu.modules.finance.dto.PerformanceResponse.StaffPerformance;
import com.ramu.modules.finance.dto.PerformanceResponse.TopItem;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Mapper
public interface PerformanceMapper {

    List<HourlySales> hourlySales(
            @Param("outletId") UUID outletId,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate
    );

    List<TopItem> topItems(
            @Param("outletId") UUID outletId,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate
    );

    List<StaffPerformance> staffPerformance(
            @Param("outletId") UUID outletId,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate
    );
}
