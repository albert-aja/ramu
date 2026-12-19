package com.ramu.config.security;

import java.util.UUID;

public record RamuPrincipal(
        UUID authUserId,
        String actorType,
        UUID staffId,
        UUID customerId,
        UUID outletId,
        String role,
        String email
) {
    public boolean isStaff() {
        return "staff".equals(actorType) && staffId != null;
    }

    public boolean isCustomer() {
        return "customer".equals(actorType) && customerId != null;
    }
}
