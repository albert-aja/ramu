package com.ramu.config.security;

import com.ramu.common.ApiException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class SecurityUtils {

    private SecurityUtils() {}

    public static RamuPrincipal currentPrincipal() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !(auth.getPrincipal() instanceof RamuPrincipal principal)) {
            throw ApiException.unauthorized("Authenticated principal required");
        }
        return principal;
    }

    public static RamuPrincipal currentPrincipalOrNull() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof RamuPrincipal principal) {
            return principal;
        }
        return null;
    }
}
