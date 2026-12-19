package com.ramu.modules.payments.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.common.MoneyUtils;
import com.ramu.modules.payments.entity.CashSession;
import com.ramu.modules.payments.entity.Payment;
import com.ramu.modules.payments.mapper.CashSessionMapper;
import com.ramu.modules.payments.mapper.PaymentMapper;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class CashSessionService {

    private final CashSessionMapper cashSessionMapper;
    private final PaymentMapper paymentMapper;

    public CashSession getActiveSession(UUID outletId, UUID staffId) {
        return cashSessionMapper.selectOne(new LambdaQueryWrapper<CashSession>()
                .eq(CashSession::getOutletId, outletId)
                .eq(CashSession::getOpenedByStaffId, staffId)
                .eq(CashSession::getStatus, "open"));
    }

    @Transactional
    public CashSession openSession(OpenCashSessionRequest req, UUID staffId) {
        CashSession existing = getActiveSession(req.outletId(), staffId);
        if (existing != null) {
            throw ApiException.conflict(ErrorCode.CASH_SESSION_ALREADY_OPEN,
                    "Cash drawer session is already open for this staff member");
        }
        CashSession s = new CashSession();
        s.setId(UUID.randomUUID());
        s.setOutletId(req.outletId());
        s.setOpenedByStaffId(staffId);
        s.setOpeningFloat(MoneyUtils.scaleMoney(req.openingFloat()));
        s.setStatus("open");
        s.setOpenedAt(OffsetDateTime.now(ZoneOffset.UTC));
        s.setNotes(req.notes());
        cashSessionMapper.insert(s);
        return s;
    }

    @Transactional
    public CashSession closeSession(UUID sessionId, CloseCashSessionRequest req, UUID staffId) {
        CashSession s = cashSessionMapper.selectById(sessionId);
        if (s == null) {
            throw ApiException.notFound("Cash session not found: " + sessionId);
        }
        if (!"open".equals(s.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Cash session is already closed");
        }
        List<Payment> cashPayments = paymentMapper.selectList(new LambdaQueryWrapper<Payment>()
                .eq(Payment::getCashSessionId, sessionId)
                .eq(Payment::getMethod, "cash")
                .eq(Payment::getStatus, "paid"));
        BigDecimal cashSales = cashPayments.stream()
                .map(Payment::getAmount)
                .reduce(MoneyUtils.zeroMoney(), BigDecimal::add);

        BigDecimal expected = MoneyUtils.scaleMoney(s.getOpeningFloat().add(cashSales));
        BigDecimal actual = MoneyUtils.scaleMoney(req.actualCash());
        BigDecimal variance = MoneyUtils.scaleMoney(actual.subtract(expected));

        s.setClosedByStaffId(staffId);
        s.setExpectedCash(expected);
        s.setActualCash(actual);
        s.setVariance(variance);
        s.setStatus("closed");
        s.setClosedAt(OffsetDateTime.now(ZoneOffset.UTC));
        if (req.notes() != null && !req.notes().isBlank()) {
            s.setNotes(req.notes());
        }
        cashSessionMapper.updateById(s);
        return s;
    }

    public record OpenCashSessionRequest(
            @NotNull UUID outletId,
            @NotNull @DecimalMin("0.00") BigDecimal openingFloat,
            String notes
    ) {}

    public record CloseCashSessionRequest(
            @NotNull @DecimalMin("0.00") BigDecimal actualCash,
            String notes
    ) {}
}
