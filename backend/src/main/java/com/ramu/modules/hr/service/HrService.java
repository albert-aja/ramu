package com.ramu.modules.hr.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.config.security.RamuPrincipal;
import com.ramu.config.security.SecurityUtils;
import com.ramu.modules.hr.dto.ShiftRequest;
import com.ramu.modules.hr.dto.StaffDto;
import com.ramu.modules.hr.dto.StaffRequest;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.entity.StaffShift;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.hr.mapper.StaffShiftMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class HrService {

    private final StaffMapper staffMapper;
    private final StaffShiftMapper shiftMapper;
    private final PasswordEncoder passwordEncoder;

    public List<StaffDto> listStaff(UUID outletId) {
        return staffMapper.selectList(new LambdaQueryWrapper<Staff>()
                        .eq(outletId != null, Staff::getOutletId, outletId)
                        .orderByAsc(Staff::getFullName))
                .stream()
                .map(StaffDto::from)
                .toList();
    }

    public StaffDto createStaff(StaffRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Staff s = new Staff();
        s.setId(UUID.randomUUID());
        applyStaff(s, req);
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        staffMapper.insert(s);
        return StaffDto.from(s);
    }

    public StaffDto updateStaff(UUID id, StaffRequest req) {
        Staff s = staffMapper.selectById(id);
        if (s == null) {
            throw ApiException.notFound("Staff not found: " + id);
        }
        applyStaff(s, req);
        s.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        staffMapper.updateById(s);
        return StaffDto.from(s);
    }

    public List<StaffShift> listShifts(UUID outletId, UUID staffId) {
        return shiftMapper.selectList(new LambdaQueryWrapper<StaffShift>()
                .eq(outletId != null, StaffShift::getOutletId, outletId)
                .eq(staffId != null, StaffShift::getStaffId, staffId)
                .orderByDesc(StaffShift::getScheduledStart));
    }

    public StaffShift createShift(ShiftRequest req) {
        if (!req.scheduledEnd().isAfter(req.scheduledStart())) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR, "scheduledEnd must be after scheduledStart");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        StaffShift shift = new StaffShift();
        shift.setId(UUID.randomUUID());
        shift.setStaffId(req.staffId());
        shift.setOutletId(req.outletId());
        shift.setScheduledStart(req.scheduledStart());
        shift.setScheduledEnd(req.scheduledEnd());
        shift.setStatus(req.status() != null ? req.status() : "scheduled");
        shift.setNotes(req.notes());
        shift.setCreatedAt(now);
        shift.setUpdatedAt(now);
        shiftMapper.insert(shift);
        return shift;
    }

    public StaffShift updateShift(UUID id, ShiftRequest req) {
        StaffShift shift = requireShift(id);
        if (!req.scheduledEnd().isAfter(req.scheduledStart())) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR, "scheduledEnd must be after scheduledStart");
        }
        shift.setStaffId(req.staffId());
        shift.setOutletId(req.outletId());
        shift.setScheduledStart(req.scheduledStart());
        shift.setScheduledEnd(req.scheduledEnd());
        if (req.status() != null) {
            shift.setStatus(req.status());
        }
        shift.setNotes(req.notes());
        shift.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        shiftMapper.updateById(shift);
        return shift;
    }

    public StaffShift clockIn(UUID shiftId) {
        StaffShift shift = requireShift(shiftId);
        requireClockAccess(shift);
        if (!"scheduled".equals(shift.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Shift cannot be clocked in from status: " + shift.getStatus());
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        shift.setActualClockIn(now);
        shift.setStatus("clocked_in");
        shift.setUpdatedAt(now);
        shiftMapper.updateById(shift);
        return shift;
    }

    public StaffShift clockOut(UUID shiftId) {
        StaffShift shift = requireShift(shiftId);
        requireClockAccess(shift);
        if (!"clocked_in".equals(shift.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Shift cannot be clocked out from status: " + shift.getStatus());
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        shift.setActualClockOut(now);
        shift.setStatus("completed");
        shift.setUpdatedAt(now);
        shiftMapper.updateById(shift);
        return shift;
    }

    /** Own shift only; owners may act on any shift, managers on shifts of their outlet. */
    private void requireClockAccess(StaffShift shift) {
        RamuPrincipal principal = SecurityUtils.currentPrincipal();
        boolean own = shift.getStaffId().equals(principal.staffId());
        boolean owner = "owner".equals(principal.role());
        boolean outletManager = "manager".equals(principal.role())
                && (principal.outletId() == null || principal.outletId().equals(shift.getOutletId()));
        if (!own && !owner && !outletManager) {
            throw ApiException.forbidden(ErrorCode.FORBIDDEN, "Not allowed to clock this shift");
        }
    }

    private StaffShift requireShift(UUID shiftId) {
        StaffShift shift = shiftMapper.selectById(shiftId);
        if (shift == null) {
            throw ApiException.notFound("Shift not found: " + shiftId);
        }
        return shift;
    }

    private void applyStaff(Staff s, StaffRequest req) {
        s.setAuthUserId(req.authUserId());
        s.setOutletId(req.outletId());
        s.setFullName(req.fullName().trim());
        s.setEmail(req.email().trim().toLowerCase());
        if (req.pin() != null && !req.pin().isBlank()) {
            s.setPinHash(passwordEncoder.encode(req.pin()));
        }
        s.setRole(req.role());
        s.setPayType(req.payType());
        s.setPayRate(req.payRate());
        s.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
        s.setHiredDate(req.hiredDate() != null ? req.hiredDate() : LocalDate.now(ZoneOffset.UTC));
    }
}
