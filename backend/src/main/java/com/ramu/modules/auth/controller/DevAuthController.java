package com.ramu.modules.auth.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.nimbusds.jose.JOSEObjectType;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import com.ramu.common.ApiException;
import com.ramu.common.ApiResponse;
import com.ramu.common.ErrorCode;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.UUID;

/**
 * Dev-only convenience endpoint that mints HS256 JWTs matching the configured
 * local dev secret for seeded staff/customer emails. Never active outside
 * {@code spring.profiles.active=dev}.
 */
@RestController
@Profile("dev")
@RequestMapping("/api/v1/public")
@RequiredArgsConstructor
@Tag(name = "System & Auth (Dev Only)")
public class DevAuthController {

    private final StaffMapper staffMapper;
    private final CustomerMapper customerMapper;

    @Value("${ramu.security.jwt.hs256-secret:}")
    private String hs256Secret;

    @PostMapping("/dev-token")
    @Operation(summary = "[DEV ONLY] Mint a local HS256 JWT for an active seeded staff or customer email")
    public ApiResponse<DevTokenResponse> devToken(@Valid @RequestBody DevTokenRequest request) {
        if (hs256Secret == null || hs256Secret.length() < 32) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR,
                    "HS256 secret (>= 32 chars) required for dev-token");
        }
        String email = request.email().trim().toLowerCase();
        UUID authUserId;
        String actorType;

        Staff staff = staffMapper.selectOne(new LambdaQueryWrapper<Staff>()
                .eq(Staff::getEmail, email)
                .eq(Staff::getIsActive, true));
        if (staff != null && staff.getAuthUserId() != null) {
            authUserId = staff.getAuthUserId();
            actorType = "staff";
        } else {
            Customer customer = customerMapper.selectOne(new LambdaQueryWrapper<Customer>()
                    .eq(Customer::getEmail, email));
            if (customer == null || customer.getAuthUserId() == null) {
                throw ApiException.notFound("No active staff or customer found for email: " + email);
            }
            authUserId = customer.getAuthUserId();
            actorType = "customer";
        }

        String token = mintToken(authUserId, email);
        return ApiResponse.ok(new DevTokenResponse(token, actorType, email));
    }

    private String mintToken(UUID authUserId, String email) {
        try {
            JWSHeader header = new JWSHeader.Builder(JWSAlgorithm.HS256)
                    .type(JOSEObjectType.JWT)
                    .build();
            Instant now = Instant.now();
            JWTClaimsSet claims = new JWTClaimsSet.Builder()
                    .subject(authUserId.toString())
                    .claim("email", email)
                    .issueTime(Date.from(now))
                    .expirationTime(Date.from(now.plusSeconds(12 * 3600)))
                    .build();
            SignedJWT jwt = new SignedJWT(header, claims);
            jwt.sign(new MACSigner(hs256Secret.getBytes(StandardCharsets.UTF_8)));
            return jwt.serialize();
        } catch (Exception e) {
            throw new IllegalStateException("Failed to sign dev JWT", e);
        }
    }

    public record DevTokenRequest(@NotBlank @Email String email) {}

    public record DevTokenResponse(String accessToken, String actorType, String email) {}
}
