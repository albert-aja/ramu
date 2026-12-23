package com.ramu;

import jakarta.servlet.DispatcherType;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class RouteLockdownIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;

    @ParameterizedTest
    @ValueSource(strings = {"/", "/unknown", "/error", "/actuator/info", "/actuator/env"})
    void unlistedRouteRejectsAnonymous(String path) throws Exception {
        mockMvc.perform(get(path)).andExpect(status().isUnauthorized());
    }

    @Test
    void unlistedRouteRejectsAuthenticatedUser() throws Exception {
        String jwt = mintJwt(UUID.randomUUID(), "nobody@ramu.test");

        mockMvc.perform(get("/unknown").header("Authorization", "Bearer " + jwt))
                .andExpect(status().isForbidden());
    }

    @ParameterizedTest
    @ValueSource(strings = {"/api/v1/health", "/actuator/health", "/v3/api-docs", "/swagger-ui/index.html"})
    void listedRouteStaysPublic(String path) throws Exception {
        mockMvc.perform(get(path)).andExpect(status().isOk());
    }

    @Test
    void containerErrorDispatchIsNotBlocked() throws Exception {
        int code = mockMvc.perform(get("/error").with(request -> {
                    request.setDispatcherType(DispatcherType.ERROR);
                    return request;
                }))
                .andReturn().getResponse().getStatus();

        assertThat(code).isNotIn(401, 403);
    }
    @Test
    void missingPublicRouteReturnsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/public/nope"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error.code").value("NOT_FOUND"));
    }

    @Test
    void missingApiRouteReturnsNotFoundWhenAuthenticated() throws Exception {
        String jwt = mintJwt(UUID.randomUUID(), "nobody@ramu.test");

        mockMvc.perform(get("/api/v1/nope").header("Authorization", "Bearer " + jwt))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error.code").value("NOT_FOUND"));
    }

}
