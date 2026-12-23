package com.ramu.modules.finance.service;

import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.finance.dto.PerformanceResponse;
import com.ramu.modules.finance.mapper.PerformanceMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PerformanceService {

    private final PerformanceMapper performanceMapper;

    public PerformanceResponse getPerformance(UUID requestedOutletId, LocalDate fromDate, LocalDate toDate) {
        UUID outletId = scopedOutlet(requestedOutletId);
        return new PerformanceResponse(
                outletId,
                fromDate,
                toDate,
                performanceMapper.hourlySales(outletId, fromDate, toDate),
                performanceMapper.topItems(outletId, fromDate, toDate),
                performanceMapper.staffPerformance(outletId, fromDate, toDate)
        );
    }

    /** A manager assigned to an outlet only sees that outlet; owners may see any or all. */
    private UUID scopedOutlet(UUID requested) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        if (!"manager".equals(principal.role()) || principal.outletId() == null) {
            return requested;
        }
        if (requested != null && !requested.equals(principal.outletId())) {
            throw ApiException.forbidden(ErrorCode.FORBIDDEN, "Not allowed to view this outlet");
        }
        return principal.outletId();
    }
}
