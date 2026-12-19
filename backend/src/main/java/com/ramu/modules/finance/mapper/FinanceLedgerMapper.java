package com.ramu.modules.finance.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.finance.dto.PnlCategoryRow;
import com.ramu.modules.finance.entity.FinanceLedger;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Mapper
public interface FinanceLedgerMapper extends BaseMapper<FinanceLedger> {

    List<PnlCategoryRow> summarizePnl(
            @Param("outletId") UUID outletId,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate
    );
}
