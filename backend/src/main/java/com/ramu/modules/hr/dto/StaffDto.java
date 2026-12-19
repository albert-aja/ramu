package com.ramu.modules.hr.dto;

import com.ramu.modules.hr.entity.Staff;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;

public record StaffDto(
        UUID id,
        UUID authUserId,
        UUID outletId,
        String fullName,
        String email,
        String role,
        String payType,
        BigDecimal payRate,
        Boolean hasPin,
        Boolean isActive,
        LocalDate hiredDate,
        OffsetDateTime createdAt,
        OffsetDateTime updatedAt
) {
    public static StaffDto from(Staff s) {
        return new StaffDto(
                s.getId(),
                s.getAuthUserId(),
                s.getOutletId(),
                s.getFullName(),
                s.getEmail(),
                s.getRole(),
                s.getPayType(),
                s.getPayRate(),
                s.getPinHash() != null && !s.getPinHash().isBlank(),
                s.getIsActive(),
                s.getHiredDate(),
                s.getCreatedAt(),
                s.getUpdatedAt()
        );
    }
}
