package com.ramu;

import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.entity.StaffShift;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.hr.mapper.StaffShiftMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ShiftClockOwnershipIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private StaffShiftMapper shiftMapper;

    private Outlet outlet;
    private Outlet otherOutlet;
    private Staff cashier;
    private StaffShift shift;

    @BeforeEach
    void seed() {
        outlet = outlet();
        otherOutlet = outlet();
        cashier = staff(outlet.getId(), "cashier");
        shift = shift(cashier);
    }

    @Test
    void staffClocksOwnShiftInAndOut() throws Exception {
        clock("clock-in", cashier).andExpect(status().isOk());
        clock("clock-out", cashier).andExpect(status().isOk());
        assertThat(shiftMapper.selectById(shift.getId()).getStatus()).isEqualTo("completed");
    }

    @Test
    void staffCannotClockInCoworkerShift() throws Exception {
        Staff coworker = staff(outlet.getId(), "cashier");

        clock("clock-in", coworker)
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error.code").value("FORBIDDEN"));
        assertThat(shiftMapper.selectById(shift.getId()).getStatus()).isEqualTo("scheduled");
    }

    @Test
    void staffCannotClockOutCoworkerShift() throws Exception {
        clock("clock-in", cashier).andExpect(status().isOk());

        clock("clock-out", staff(outlet.getId(), "cashier")).andExpect(status().isForbidden());
        assertThat(shiftMapper.selectById(shift.getId()).getStatus()).isEqualTo("clocked_in");
    }

    @Test
    void managerOfShiftOutletCanClockForStaff() throws Exception {
        clock("clock-in", staff(outlet.getId(), "manager")).andExpect(status().isOk());
    }

    @Test
    void managerOfOtherOutletIsRejected() throws Exception {
        clock("clock-in", staff(otherOutlet.getId(), "manager")).andExpect(status().isForbidden());
    }

    @Test
    void ownerCanClockForStaff() throws Exception {
        clock("clock-in", staff(null, "owner")).andExpect(status().isOk());
    }

    private ResultActions clock(String action, Staff actor) throws Exception {
        return mockMvc.perform(post("/api/v1/pos/shifts/{id}/" + action, shift.getId())
                .header("Authorization", "Bearer " + mintJwt(actor.getAuthUserId(), actor.getEmail())));
    }

    private Outlet outlet() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        Outlet o = new Outlet();
        o.setId(UUID.randomUUID());
        o.setCode("S" + suffix);
        o.setName("Shift Outlet " + suffix);
        o.setTimezone("Asia/Jakarta");
        o.setCurrencyCode("IDR");
        o.setTaxRate(new BigDecimal("0.1100"));
        o.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        o.setIsActive(true);
        o.setCreatedAt(now);
        o.setUpdatedAt(now);
        outletMapper.insert(o);
        return o;
    }

    private Staff staff(UUID outletId, String role) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        Staff s = new Staff();
        s.setId(UUID.randomUUID());
        s.setAuthUserId(UUID.randomUUID());
        s.setOutletId(outletId);
        s.setFullName(role + " " + suffix);
        s.setEmail(role + "." + suffix + "@ramu.test");
        s.setRole(role);
        s.setPayType("monthly");
        s.setPayRate(new BigDecimal("5000000.00"));
        s.setIsActive(true);
        s.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        staffMapper.insert(s);
        return s;
    }

    private StaffShift shift(Staff owner) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        StaffShift s = new StaffShift();
        s.setId(UUID.randomUUID());
        s.setStaffId(owner.getId());
        s.setOutletId(owner.getOutletId());
        s.setScheduledStart(now);
        s.setScheduledEnd(now.plusHours(8));
        s.setStatus("scheduled");
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        shiftMapper.insert(s);
        return s;
    }
}
