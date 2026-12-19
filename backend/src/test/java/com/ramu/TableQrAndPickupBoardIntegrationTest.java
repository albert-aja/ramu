package com.ramu;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ramu.modules.kds.service.KdsService;
import com.ramu.modules.menu.entity.MenuCategory;
import com.ramu.modules.menu.entity.MenuItem;
import com.ramu.modules.menu.mapper.MenuCategoryMapper;
import com.ramu.modules.menu.mapper.MenuItemMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import com.ramu.modules.payments.service.PaymentService;
import com.ramu.modules.payments.service.PaymentService.CapturePaymentRequest;
import com.ramu.modules.payments.service.PaymentService.PaymentLegRequest;
import com.ramu.modules.reservations.entity.DiningTable;
import com.ramu.modules.reservations.mapper.DiningTableMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableQrAndPickupBoardIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private ObjectMapper objectMapper;
    @Autowired private OutletMapper outletMapper;
    @Autowired private DiningTableMapper tableMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private PaymentService paymentService;
    @Autowired private KdsService kdsService;

    @Test
    void resolvesTableQrPlacesAnonymousDineInOrderAndPublishesSafePickupBoard() throws Exception {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        String qrToken = "qr-" + suffix.toLowerCase();

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("Q" + suffix);
        outlet.setName("QR Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.1000"));
        outlet.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        outlet.setIsActive(true);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);

        DiningTable table = new DiningTable();
        table.setId(UUID.randomUUID());
        table.setOutletId(outlet.getId());
        table.setTableCode("T09");
        table.setCapacity(4);
        table.setStatus("available");
        table.setQrToken(qrToken);
        table.setIsActive(true);
        table.setCreatedAt(now);
        table.setUpdatedAt(now);
        tableMapper.insert(table);

        MenuCategory cat = new MenuCategory();
        cat.setId(UUID.randomUUID());
        cat.setName("Coffee " + suffix);
        cat.setStation("bar");
        cat.setSortOrder(1);
        cat.setIsActive(true);
        cat.setCreatedAt(now);
        cat.setUpdatedAt(now);
        categoryMapper.insert(cat);

        MenuItem item = new MenuItem();
        item.setId(UUID.randomUUID());
        item.setCategoryId(cat.getId());
        item.setSku("QR-LATTE-" + suffix);
        item.setName("Latte");
        item.setBasePrice(new BigDecimal("40000.00"));
        item.setSortOrder(1);
        item.setIsActive(true);
        item.setCreatedAt(now);
        item.setUpdatedAt(now);
        itemMapper.insert(item);

        // 1. Unknown QR -> 404
        mockMvc.perform(get("/api/v1/public/tables/qr/nonexistent-token"))
                .andExpect(status().isNotFound());

        // 2. Valid QR -> resolves outlet & table
        mockMvc.perform(get("/api/v1/public/tables/qr/" + qrToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.outlet.id").value(outlet.getId().toString()))
                .andExpect(jsonPath("$.data.table.tableCode").value("T09"));

        // 3. Anonymous guest order via QR token (idempotent)
        String body = objectMapper.writeValueAsString(Map.of(
                "notes", "less ice",
                "items", List.of(Map.of(
                        "menuItemId", item.getId().toString(),
                        "qty", 1
                ))
        ));
        String idempKey = "qr-ord-" + suffix;

        MvcResult createdRes = mockMvc.perform(post("/api/v1/public/table-qr/" + qrToken + "/orders")
                        .header("Idempotency-Key", idempKey)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.order.channel").value("table_qr"))
                .andExpect(jsonPath("$.data.order.fulfillmentType").value("dine_in"))
                .andExpect(jsonPath("$.data.order.diningTableId").value(table.getId().toString()))
                .andExpect(jsonPath("$.data.order.totalAmount").value(44000.0))
                .andReturn();

        JsonNode createdNode = objectMapper.readTree(createdRes.getResponse().getContentAsString());
        UUID orderId = UUID.fromString(createdNode.path("data").path("order").path("id").asText());
        String displayCode = createdNode.path("data").path("order").path("displayCode").asText();
        UUID orderItemId = UUID.fromString(createdNode.path("data").path("items").get(0).path("item").path("id").asText());

        // Replay returns same order
        mockMvc.perform(post("/api/v1/public/table-qr/" + qrToken + "/orders")
                        .header("Idempotency-Key", idempKey)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.order.id").value(orderId.toString()));

        // 4. Pay order -> appears in Pickup Board `preparing` WITHOUT PII/financial fields
        paymentService.capturePayment(orderId, "qr-pay-" + suffix,
                new CapturePaymentRequest(null, List.of(new PaymentLegRequest("ewallet_qr", new BigDecimal("44000.00"), "QR-99"))),
                null);

        mockMvc.perform(get("/api/v1/public/outlets/" + outlet.getId() + "/pickup-board"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.preparing[*].displayCode", hasItem(displayCode)))
                .andExpect(jsonPath("$.data.preparing[0].totalAmount").doesNotExist())
                .andExpect(jsonPath("$.data.preparing[0].customerId").doesNotExist());

        // 5. Mark KDS item ready -> moves to Pickup Board `ready`
        kdsService.advanceItemStatus(orderItemId, "ready");
        MvcResult readyBoard = mockMvc.perform(get("/api/v1/public/outlets/" + outlet.getId() + "/pickup-board"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.ready[*].displayCode", hasItem(displayCode)))
                .andReturn();
        assertThat(readyBoard.getResponse().getContentAsString()).doesNotContain("44000");
    }
}
