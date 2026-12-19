package com.ramu.modules.audit.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ramu.common.PageResponse;
import com.ramu.modules.audit.entity.AuditLog;
import com.ramu.modules.audit.mapper.AuditLogMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuditService {

    private final AuditLogMapper auditLogMapper;

    public AuditLog record(UUID actorStaffId, UUID outletId, String action,
                           String entityType, UUID entityId, Map<String, Object> payload) {
        AuditLog log = new AuditLog();
        log.setId(UUID.randomUUID());
        log.setActorStaffId(actorStaffId);
        log.setOutletId(outletId);
        log.setAction(action);
        log.setEntityType(entityType);
        log.setEntityId(entityId);
        log.setPayload(payload != null ? payload : Map.of());
        log.setCreatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        auditLogMapper.insert(log);
        return log;
    }

    public PageResponse<AuditLog> query(UUID outletId, String entityType, String action, int page, int size) {
        LambdaQueryWrapper<AuditLog> wrapper = new LambdaQueryWrapper<AuditLog>()
                .eq(outletId != null, AuditLog::getOutletId, outletId)
                .eq(entityType != null && !entityType.isBlank(), AuditLog::getEntityType, entityType)
                .eq(action != null && !action.isBlank(), AuditLog::getAction, action)
                .orderByDesc(AuditLog::getCreatedAt);
        IPage<AuditLog> result = auditLogMapper.selectPage(new Page<>(page, size), wrapper);
        return PageResponse.from(result);
    }
}
