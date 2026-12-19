package com.ramu;

import com.nimbusds.jose.JOSEObjectType;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import io.zonky.test.db.postgres.embedded.EmbeddedPostgres;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.DockerClientFactory;
import org.testcontainers.containers.PostgreSQLContainer;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.UUID;

/**
 * Real PostgreSQL integration test base.
 * Resolution order:
 *   1. TEST_DB_URL env var (external Postgres test DB)
 *   2. Testcontainers postgres:16-alpine (when Docker is running)
 *   3. Embedded native PostgreSQL (io.zonky.test:embedded-postgres)
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
public abstract class AbstractPostgresIntegrationTest {

    protected static final String TEST_JWT_SECRET = "ramu-test-hs256-jwt-secret-minimum-32-bytes-long!";

    private static final String JDBC_URL;
    private static final String USERNAME;
    private static final String PASSWORD;

    static {
        String extUrl = System.getenv("TEST_DB_URL");
        if (extUrl != null && !extUrl.isBlank()) {
            JDBC_URL = extUrl;
            USERNAME = System.getenv().getOrDefault("TEST_DB_USERNAME", "ramu");
            PASSWORD = System.getenv().getOrDefault("TEST_DB_PASSWORD", "ramu_dev_pass");
        } else if (isDockerAvailable()) {
            PostgreSQLContainer<?> pg = new PostgreSQLContainer<>("postgres:16-alpine")
                    .withDatabaseName("ramu_test")
                    .withUsername("ramu")
                    .withPassword("ramu_test");
            pg.start();
            JDBC_URL = pg.getJdbcUrl();
            USERNAME = pg.getUsername();
            PASSWORD = pg.getPassword();
        } else {
            try {
                EmbeddedPostgres embedded = EmbeddedPostgres.builder().start();
                Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                    try {
                        embedded.close();
                    } catch (Exception ignored) {
                    }
                }));
                JDBC_URL = embedded.getJdbcUrl("postgres", "postgres");
                USERNAME = "postgres";
                PASSWORD = "postgres";
            } catch (Exception e) {
                throw new RuntimeException("Failed to start embedded PostgreSQL for tests", e);
            }
        }
    }

    private static boolean isDockerAvailable() {
        try {
            return DockerClientFactory.instance().isDockerAvailable();
        } catch (Throwable t) {
            return false;
        }
    }

    @DynamicPropertySource
    static void registerDatasource(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", () -> JDBC_URL);
        registry.add("spring.datasource.username", () -> USERNAME);
        registry.add("spring.datasource.password", () -> PASSWORD);
    }

    protected String mintJwt(UUID authUserId, String email) {
        try {
            JWSHeader header = new JWSHeader.Builder(JWSAlgorithm.HS256)
                    .type(JOSEObjectType.JWT)
                    .build();
            Instant now = Instant.now();
            JWTClaimsSet claims = new JWTClaimsSet.Builder()
                    .subject(authUserId.toString())
                    .claim("email", email)
                    .issueTime(Date.from(now))
                    .expirationTime(Date.from(now.plusSeconds(3600)))
                    .build();
            SignedJWT jwt = new SignedJWT(header, claims);
            jwt.sign(new MACSigner(TEST_JWT_SECRET.getBytes(StandardCharsets.UTF_8)));
            return jwt.serialize();
        } catch (Exception e) {
            throw new RuntimeException("Failed to mint test JWT", e);
        }
    }
}
