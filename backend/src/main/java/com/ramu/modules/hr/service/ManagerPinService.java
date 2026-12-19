package com.ramu.modules.hr.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

/**
 * Verifies BCrypt-hashed manager/owner override PINs for sensitive actions
 * (voids, refunds, manual stock adjustments, manual loyalty adjustments).
 * Never logs or persists raw PIN values.
 */
@Service
@RequiredArgsConstructor
public class ManagerPinService {

    private final StaffMapper staffMapper;
    private final PasswordEncoder passwordEncoder;

    public Staff verifyPin(UUID outletId, String rawPin) {
        if (rawPin == null || rawPin.isBlank()) {
            throw ApiException.forbidden(ErrorCode.INVALID_MANAGER_PIN, "Manager PIN is required");
        }
        List<Staff> approvers = staffMapper.selectList(new LambdaQueryWrapper<Staff>()
                .in(Staff::getRole, List.of("owner", "manager"))
                .eq(Staff::getIsActive, true)
                .isNotNull(Staff::getPinHash)
                .and(outletId != null, w -> w.isNull(Staff::getOutletId).or().eq(Staff::getOutletId, outletId)));

        for (Staff approver : approvers) {
            if (passwordEncoder.matches(rawPin, approver.getPinHash())) {
                return approver;
            }
        }
        throw ApiException.forbidden(ErrorCode.INVALID_MANAGER_PIN, "Invalid manager override PIN");
    }
}
