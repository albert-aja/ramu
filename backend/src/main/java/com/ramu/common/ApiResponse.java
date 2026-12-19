package com.ramu.common;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record ApiResponse<T>(
        boolean success,
        T data,
        ApiError error,
        OffsetDateTime timestamp
) {
    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(true, data, null, OffsetDateTime.now(ZoneOffset.UTC));
    }

    public static <T> ApiResponse<T> ok() {
        return new ApiResponse<>(true, null, null, OffsetDateTime.now(ZoneOffset.UTC));
    }

    public static <T> ApiResponse<T> fail(ErrorCode code, String message) {
        return new ApiResponse<>(false, null, new ApiError(code.name(), message, null), OffsetDateTime.now(ZoneOffset.UTC));
    }

    public static <T> ApiResponse<T> fail(ErrorCode code, String message, Map<String, Object> details) {
        return new ApiResponse<>(false, null, new ApiError(code.name(), message, details), OffsetDateTime.now(ZoneOffset.UTC));
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record ApiError(String code, String message, Map<String, Object> details) {}
}
