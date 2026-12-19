package com.ramu.modules.reservations.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.modules.reservations.entity.DiningTable;
import com.ramu.modules.reservations.entity.Reservation;
import com.ramu.modules.reservations.mapper.DiningTableMapper;
import com.ramu.modules.reservations.mapper.ReservationMapper;
import jakarta.validation.constraints.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ReservationService {

    private final DiningTableMapper tableMapper;
    private final ReservationMapper reservationMapper;

    public List<DiningTable> listOutletTables(UUID outletId) {
        return tableMapper.selectList(new LambdaQueryWrapper<DiningTable>()
                .eq(DiningTable::getOutletId, outletId)
                .eq(DiningTable::getIsActive, true)
                .orderByAsc(DiningTable::getTableCode));
    }

    public Reservation createReservation(UUID customerId, ReservationRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Reservation r = new Reservation();
        r.setId(UUID.randomUUID());
        r.setOutletId(req.outletId());
        r.setCustomerId(customerId);
        r.setDiningTableId(req.diningTableId());
        r.setGuestName(req.guestName().trim());
        r.setGuestPhone(req.guestPhone());
        r.setPartySize(req.partySize());
        r.setReservedFor(req.reservedFor());
        r.setStatus("pending");
        r.setNotes(req.notes());
        r.setCreatedAt(now);
        r.setUpdatedAt(now);
        reservationMapper.insert(r);
        return r;
    }

    public List<Reservation> listForCustomer(UUID customerId) {
        return reservationMapper.selectList(new LambdaQueryWrapper<Reservation>()
                .eq(Reservation::getCustomerId, customerId)
                .orderByDesc(Reservation::getReservedFor));
    }

    public List<Reservation> listForOutlet(UUID outletId) {
        return reservationMapper.selectList(new LambdaQueryWrapper<Reservation>()
                .eq(Reservation::getOutletId, outletId)
                .orderByAsc(Reservation::getReservedFor));
    }

    public Reservation updateStatus(UUID id, String status, UUID diningTableId) {
        Reservation r = reservationMapper.selectById(id);
        if (r == null) {
            throw ApiException.notFound("Reservation not found: " + id);
        }
        r.setStatus(status);
        if (diningTableId != null) {
            r.setDiningTableId(diningTableId);
        }
        r.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        reservationMapper.updateById(r);
        return r;
    }

    public record ReservationRequest(
            @NotNull UUID outletId,
            UUID diningTableId,
            @NotBlank @Size(max = 120) String guestName,
            @Size(max = 32) String guestPhone,
            @NotNull @Min(1) Integer partySize,
            @NotNull OffsetDateTime reservedFor,
            String notes
    ) {}
}
