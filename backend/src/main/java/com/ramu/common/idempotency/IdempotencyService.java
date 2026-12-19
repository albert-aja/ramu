package com.ramu.common.idempotency;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class IdempotencyService {

    private static final TypeReference<Map<String, Object>> MAP_TYPE = new TypeReference<>() {};

    private final IdempotencyRecordMapper mapper;
    private final ObjectMapper objectMapper;

    public <T> Optional<T> findExisting(String scope, String idempotencyKey, Class<T> type) {
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            return Optional.empty();
        }
        IdempotencyRecord record = mapper.selectOne(new LambdaQueryWrapper<IdempotencyRecord>()
                .eq(IdempotencyRecord::getScope, scope)
                .eq(IdempotencyRecord::getIdempotencyKey, idempotencyKey.trim()));
        if (record == null || record.getResponseBody() == null) {
            return Optional.empty();
        }
        return Optional.of(objectMapper.convertValue(record.getResponseBody(), type));
    }

    public void save(String scope, String idempotencyKey, int statusCode, Object responsePayload) {
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            return;
        }
        IdempotencyRecord record = new IdempotencyRecord();
        record.setId(UUID.randomUUID());
        record.setScope(scope);
        record.setIdempotencyKey(idempotencyKey.trim());
        record.setResponseStatus(statusCode);
        record.setResponseBody(objectMapper.convertValue(responsePayload, MAP_TYPE));
        record.setCreatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        mapper.insert(record);
    }
}
