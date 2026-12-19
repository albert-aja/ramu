package com.ramu;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ramu.modules.audit.entity.AuditLog;
import com.ramu.modules.audit.mapper.AuditLogMapper;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ManagerPinOverrideIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private ObjectMapper objectMapper;
    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private CustomerMapper customerMapper;
    @Autowired private AuditLogMapper auditLogMapper;
    @Autowired private PasswordEncoder passwordEncoder;

    @Test
    void validPinSucceedsAndWritesAuditLogWithoutRawPinWhileInvalidPinIsRejected() throws Exception {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        String rawPin = "654321";

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("M" + suffix);
        outlet.setName("Mgr Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.1100"));
        outlet.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        outlet.setIsActive(true);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);

        Staff manager = new Staff();
        manager.setId(UUID.randomUUID());
        manager.setAuthUserId(UUID.randomUUID());
        manager.setOutletId(outlet.getId());
        manager.setFullName("Manager " + suffix);
        manager.setEmail("mgr." + suffix + "@ramu.test");
        manager.setRole("manager");
        manager.setPinHash(passwordEncoder.encode(rawPin));
        manager.setPayType("monthly");
        manager.setPayRate(new BigDecimal("10000000.00"));
        manager.setIsActive(true);
        manager.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        manager.setCreatedAt(now);
        manager.setUpdatedAt(now);
        staffMapper.insert(manager);

        Customer customer = new Customer();
        customer.setId(UUID.randomUUID());
        customer.setAuthUserId(UUID.randomUUID());
        customer.setFullName("Member " + suffix);
        customer.setPointsBalance(10L);
        customer.setVersion(0);
        customer.setCreatedAt(now);
        customer.setUpdatedAt(now);
        customerMapper.insert(customer);

        String jwt = mintJwt(manager.getAuthUserId(), manager.getEmail());

        // 1. Invalid PIN -> 403 INVALID_MANAGER_PIN, zero mutation, zero audit entry
        String badBody = objectMapper.writeValueAsString(Map.of(
                "customerId", customer.getId().toString(),
                "outletId", outlet.getId().toString(),
                "pointsDelta", 25,
                "reason", "Compensation",
                "managerPin", "000000"
        ));
        mockMvc.perform(post("/api/v1/admin/loyalty/adjust")
                        .header("Authorization", "Bearer " + jwt)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(badBody))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error.code").value("INVALID_MANAGER_PIN"));
        assertThat(customerMapper.selectById(customer.getId()).getPointsBalance()).isEqualTo(10L);

        // 2. Valid PIN -> 200, balance updated, audit_logs JSONB written without raw PIN
        String goodBody = objectMapper.writeValueAsString(Map.of(
                "customerId", customer.getId().toString(),
                "outletId", outlet.getId().toString(),
                "pointsDelta", 25,
                "reason", "VIP goodwill",
                "managerPin", rawPin
        ));
        mockMvc.perform(post("/api/v1/admin/loyalty/adjust")
                        .header("Authorization", "Bearer " + jwt)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(goodBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.pointsBalance").value(35));

        assertThat(customerMapper.selectById(customer.getId()).getPointsBalance()).isEqualTo(35L);
        List<AuditLog> logs = auditLogMapper.selectList(new LambdaQueryWrapper<AuditLog>()
                .eq(AuditLog::getEntityId, customer.getId())
                .eq(AuditLog::getAction, "LOYALTY_MANUAL_ADJUST"));
        assertThat(logs).hasSize(1);
        assertThat(logs.get(0).getActorStaffId()).isEqualTo(manager.getId());
        assertThat(logs.get(0).getPayload().toString()).doesNotContain(rawPin);
        assertThat(logs.get(0).getPayload()).containsEntry("reason", "VIP goodwill");
    }
}
