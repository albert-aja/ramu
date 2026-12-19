package com.ramu;

import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.inventory.entity.InventoryItem;
import com.ramu.modules.inventory.mapper.InventoryItemMapper;
import com.ramu.modules.menu.entity.MenuCategory;
import com.ramu.modules.menu.entity.MenuItem;
import com.ramu.modules.menu.mapper.MenuCategoryMapper;
import com.ramu.modules.menu.mapper.MenuItemMapper;
import com.ramu.modules.orders.dto.OrderDtos.CreateOrderRequest;
import com.ramu.modules.orders.dto.OrderDtos.OrderDetailResponse;
import com.ramu.modules.orders.dto.OrderDtos.OrderLineRequest;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import com.ramu.modules.payments.service.PaymentService;
import com.ramu.modules.payments.service.PaymentService.CapturePaymentRequest;
import com.ramu.modules.payments.service.PaymentService.PaymentLegRequest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class PosOrdersAndWasteQueryIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private InventoryItemMapper invItemMapper;
    @Autowired private OrderService orderService;
    @Autowired private PaymentService paymentService;

    @Test
    void listsPosOutletOrdersFilteredAndUnfilteredAndActiveInventoryItemsForStaff() throws Exception {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("Q" + suffix);
        outlet.setName("Query Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.0000"));
        outlet.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        outlet.setIsActive(true);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);

        Staff cashier = new Staff();
        cashier.setId(UUID.randomUUID());
        cashier.setAuthUserId(UUID.randomUUID());
        cashier.setOutletId(outlet.getId());
        cashier.setFullName("Cashier " + suffix);
        cashier.setEmail("posq." + suffix + "@ramu.test");
        cashier.setRole("cashier");
        cashier.setPayType("hourly");
        cashier.setPayRate(new BigDecimal("35000.00"));
        cashier.setIsActive(true);
        cashier.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        cashier.setCreatedAt(now);
        cashier.setUpdatedAt(now);
        staffMapper.insert(cashier);

        MenuCategory cat = new MenuCategory();
        cat.setId(UUID.randomUUID());
        cat.setName("Cat " + suffix);
        cat.setStation("bar");
        cat.setSortOrder(1);
        cat.setIsActive(true);
        cat.setCreatedAt(now);
        cat.setUpdatedAt(now);
        categoryMapper.insert(cat);

        MenuItem item = new MenuItem();
        item.setId(UUID.randomUUID());
        item.setCategoryId(cat.getId());
        item.setSku("PQ-" + suffix);
        item.setName("Flat White");
        item.setBasePrice(new BigDecimal("35000.00"));
        item.setSortOrder(1);
        item.setIsActive(true);
        item.setCreatedAt(now);
        item.setUpdatedAt(now);
        itemMapper.insert(item);

        OrderDetailResponse pending = orderService.createOrder(
                new CreateOrderRequest(outlet.getId(), "pos", "dine_in", null, null, null, null,
                        List.of(new OrderLineRequest(item.getId(), 1, List.of(), null))),
                "pq-1-" + suffix, null, cashier.getId()
        );
        OrderDetailResponse queued = orderService.createOrder(
                new CreateOrderRequest(outlet.getId(), "pos", "pickup", null, null, null, null,
                        List.of(new OrderLineRequest(item.getId(), 1, List.of(), null))),
                "pq-2-" + suffix, null, cashier.getId()
        );
        paymentService.capturePayment(queued.order().getId(), "pq-pay-" + suffix,
                new CapturePaymentRequest(null, List.of(new PaymentLegRequest("cash", new BigDecimal("35000.00"), null))),
                cashier.getId());

        InventoryItem activeInv = new InventoryItem();
        activeInv.setId(UUID.randomUUID());
        activeInv.setSku("ACT-" + suffix);
        activeInv.setName("Whole Milk " + suffix);
        activeInv.setItemType("ingredient");
        activeInv.setUnit("ml");
        activeInv.setReorderPoint(new BigDecimal("500.000"));
        activeInv.setUnitCost(new BigDecimal("0.0250"));
        activeInv.setIsActive(true);
        activeInv.setCreatedAt(now);
        activeInv.setUpdatedAt(now);
        invItemMapper.insert(activeInv);

        InventoryItem inactiveInv = new InventoryItem();
        inactiveInv.setId(UUID.randomUUID());
        inactiveInv.setSku("INA-" + suffix);
        inactiveInv.setName("Archived Syrup " + suffix);
        inactiveInv.setItemType("ingredient");
        inactiveInv.setUnit("ml");
        inactiveInv.setReorderPoint(new BigDecimal("100.000"));
        inactiveInv.setUnitCost(new BigDecimal("0.0500"));
        inactiveInv.setIsActive(false);
        inactiveInv.setCreatedAt(now);
        inactiveInv.setUpdatedAt(now);
        invItemMapper.insert(inactiveInv);

        String jwt = mintJwt(cashier.getAuthUserId(), cashier.getEmail());

        // Unfiltered orders -> returns both orders for outlet
        mockMvc.perform(get("/api/v1/pos/outlets/" + outlet.getId() + "/orders")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[*].id", containsInAnyOrder(
                        pending.order().getId().toString(),
                        queued.order().getId().toString()
                )));

        // Filtered orders -> only pending_payment
        mockMvc.perform(get("/api/v1/pos/outlets/" + outlet.getId() + "/orders")
                        .param("status", "pending_payment")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].id").value(pending.order().getId().toString()));

        // POS inventory items -> includes active, excludes inactive
        mockMvc.perform(get("/api/v1/pos/inventory-items")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[*].sku", hasItem("ACT-" + suffix)))
                .andExpect(jsonPath("$.data[*].sku", not(hasItem("INA-" + suffix))));
    }
}
