package com.ramu;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.OffsetDateTime;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class SalesPerformanceIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private JdbcTemplate jdbc;

    private UUID outlet;
    private UUID otherOutlet;
    private Actor manager;
    private Actor cashier;
    private UUID latte;
    private UUID cookie;
    private int ticket;

    private record Actor(UUID id, UUID authUserId, String email) {}

    @BeforeEach
    void seed() {
        outlet = outlet();
        otherOutlet = outlet();
        manager = staff(outlet, "manager", "Mira Manager");
        cashier = staff(outlet, "cashier", "Cici Cashier");
        Actor barista = staff(outlet, "barista", "Bimo Barista");
        UUID category = UUID.randomUUID();
        jdbc.update("INSERT INTO menu_categories (id, name, station) VALUES (?, 'Perf', 'bar')", category);
        latte = menuItem(category, "Latte");
        cookie = menuItem(category, "Cookie");

        // Monday 09:15 and 09:45 Jakarta time, by the cashier.
        UUID first = order(cashier.id(), "completed", "2031-03-03T02:15:00Z", "paid", 50000);
        item(first, latte, "Latte", 2, 40000);
        item(first, cookie, "Cookie", 1, 10000);
        item(order(cashier.id(), "queued", "2031-03-03T02:45:00Z", "paid", 20000), latte, "Latte", 1, 20000);
        // Tuesday 12:00, mobile order with no staff member.
        item(order(null, "completed", "2031-03-04T05:00:00Z", "paid", 10000), cookie, "Cookie", 1, 10000);
        // None of these count as sales.
        item(order(cashier.id(), "cancelled", "2031-03-03T02:00:00Z", "voided", 99000), latte, "Latte", 9, 99000);
        item(order(cashier.id(), "completed", "2031-03-03T02:00:00Z", "refunded", 88000), latte, "Latte", 8, 88000);
        item(order(cashier.id(), "pending_payment", "2031-03-03T02:00:00Z", null, 77000), latte, "Latte", 7, 77000);

        shift(cashier.id(), "2031-03-03T01:00:00Z", "2031-03-03T05:00:00Z");
        shift(barista.id(), "2031-03-03T01:00:00Z", "2031-03-03T03:00:00Z");
    }

    @Test
    void reportsHourlySalesTopItemsAndStaffProductivity() throws Exception {
        report(manager, outlet)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.hourly.length()").value(2))
                .andExpect(jsonPath("$.data.hourly[0].dayOfWeek").value(1))
                .andExpect(jsonPath("$.data.hourly[0].hour").value(9))
                .andExpect(jsonPath("$.data.hourly[0].orderCount").value(2))
                .andExpect(jsonPath("$.data.hourly[0].salesAmount").value(70000.0))
                .andExpect(jsonPath("$.data.hourly[1].dayOfWeek").value(2))
                .andExpect(jsonPath("$.data.hourly[1].hour").value(12))
                .andExpect(jsonPath("$.data.topItems.length()").value(2))
                .andExpect(jsonPath("$.data.topItems[0].itemName").value("Latte"))
                .andExpect(jsonPath("$.data.topItems[0].qtySold").value(3))
                .andExpect(jsonPath("$.data.topItems[0].salesAmount").value(60000.0))
                .andExpect(jsonPath("$.data.topItems[1].qtySold").value(2))
                .andExpect(jsonPath("$.data.staff.length()").value(2))
                .andExpect(jsonPath("$.data.staff[0].fullName").value("Cici Cashier"))
                .andExpect(jsonPath("$.data.staff[0].orderCount").value(2))
                .andExpect(jsonPath("$.data.staff[0].salesAmount").value(70000.0))
                .andExpect(jsonPath("$.data.staff[0].hoursWorked").value(4.0))
                .andExpect(jsonPath("$.data.staff[0].salesPerHour").value(17500.0))
                .andExpect(jsonPath("$.data.staff[1].fullName").value("Bimo Barista"))
                .andExpect(jsonPath("$.data.staff[1].orderCount").value(0))
                .andExpect(jsonPath("$.data.staff[1].hoursWorked").value(2.0));
    }

    @Test
    void managerWithoutOutletFilterSeesOnlyOwnOutlet() throws Exception {
        report(manager, null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.outletId").value(outlet.toString()));
    }

    @Test
    void managerCannotReadAnotherOutlet() throws Exception {
        report(manager, otherOutlet).andExpect(status().isForbidden());
    }

    @Test
    void cashierCannotReadReport() throws Exception {
        report(cashier, outlet).andExpect(status().isForbidden());
    }

    private ResultActions report(Actor actor, UUID outletId) throws Exception {
        var request = get("/api/v1/admin/finance/performance")
                .param("fromDate", "2031-03-01")
                .param("toDate", "2031-03-31")
                .header("Authorization", "Bearer " + mintJwt(actor.authUserId(), actor.email()));
        if (outletId != null) {
            request.param("outletId", outletId.toString());
        }
        return mockMvc.perform(request);
    }

    private UUID outlet() {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO outlets (id, code, name) VALUES (?, ?, 'Perf Outlet')",
                id, "P" + id.toString().substring(0, 8));
        return id;
    }

    private Actor staff(UUID outletId, String role, String name) {
        Actor actor = new Actor(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID() + "@ramu.test");
        jdbc.update("INSERT INTO staff (id, auth_user_id, outlet_id, full_name, email, role, pay_type) "
                        + "VALUES (?, ?, ?, ?, ?, ?, 'monthly')",
                actor.id(), actor.authUserId(), outletId, name, actor.email(), role);
        return actor;
    }

    private UUID menuItem(UUID category, String name) {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO menu_items (id, category_id, sku, name, base_price) VALUES (?, ?, ?, ?, 10000)",
                id, category, "SKU" + id.toString().substring(0, 12), name);
        return id;
    }

    private UUID order(UUID staffId, String status, String at, String paymentStatus, int total) {
        UUID id = UUID.randomUUID();
        OffsetDateTime time = OffsetDateTime.parse(at);
        jdbc.update("INSERT INTO orders (id, outlet_id, business_date, ticket_number, display_code, staff_id, "
                        + "channel, fulfillment_type, status, total_amount, paid_at) "
                        + "VALUES (?, ?, ?, ?, 'P-1', ?, 'pos', 'dine_in', ?, ?, ?)",
                id, outlet, time.toLocalDate(), ++ticket, staffId, status, total,
                paymentStatus == null ? null : time);
        if (paymentStatus != null) {
            jdbc.update("INSERT INTO payments (id, order_id, outlet_id, method, amount, status, paid_at) "
                            + "VALUES (?, ?, ?, 'cash', ?, ?, ?)",
                    UUID.randomUUID(), id, outlet, total, paymentStatus, time);
        }
        return id;
    }

    private void item(UUID order, UUID menuItem, String name, int qty, int lineTotal) {
        jdbc.update("INSERT INTO order_items (id, order_id, menu_item_id, item_name, station, qty, unit_price, line_total) "
                        + "VALUES (?, ?, ?, ?, 'bar', ?, ?, ?)",
                UUID.randomUUID(), order, menuItem, name, qty, lineTotal / qty, lineTotal);
    }

    private void shift(UUID staffId, String in, String out) {
        OffsetDateTime start = OffsetDateTime.parse(in);
        OffsetDateTime end = OffsetDateTime.parse(out);
        jdbc.update("INSERT INTO staff_shifts (id, staff_id, outlet_id, scheduled_start, scheduled_end, "
                        + "actual_clock_in, actual_clock_out, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'completed')",
                UUID.randomUUID(), staffId, outlet, start, end, start, end);
    }
}
