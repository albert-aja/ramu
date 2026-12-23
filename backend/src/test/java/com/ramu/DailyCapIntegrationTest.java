package com.ramu;

import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.menu.entity.MenuCategory;
import com.ramu.modules.menu.entity.MenuItem;
import com.ramu.modules.menu.mapper.MenuCategoryMapper;
import com.ramu.modules.menu.mapper.MenuItemMapper;
import com.ramu.modules.menu.service.DailyStockService;
import com.ramu.modules.menu.service.MenuService;
import com.ramu.modules.orders.dto.OrderDtos.*;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.orders.service.OrderExpiryJob;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class DailyCapIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private MenuService menuService;
    @Autowired private DailyStockService dailyStockService;
    @Autowired private OrderService orderService;
    @Autowired private OrderExpiryJob expiryJob;
    @Autowired private OrderMapper orderMapper;

    private Outlet outlet;
    private MenuItem special;

    @BeforeEach
    void seed() {
        outlet = outlet();
        special = menuItem();
    }

    @Test
    void uncappedItemHasNoLimit() {
        order(50);

        assertThat(portionsLeft()).isNull();
    }

    @Test
    void parallelOrdersNeverOversell() throws Exception {
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 3);

        ExecutorService pool = Executors.newFixedThreadPool(8);
        CountDownLatch start = new CountDownLatch(1);
        List<Future<?>> futures = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                return order(1);
            }));
        }
        start.countDown();
        int wins = 0;
        List<Throwable> losses = new ArrayList<>();
        for (Future<?> f : futures) {
            try {
                f.get(30, TimeUnit.SECONDS);
                wins++;
            } catch (ExecutionException e) {
                losses.add(e.getCause());
            }
        }
        pool.shutdown();

        assertThat(wins).isEqualTo(3);
        assertThat(losses).hasSize(5).allSatisfy(e ->
                assertThat(((ApiException) e).getErrorCode()).isEqualTo(ErrorCode.DAILY_LIMIT_REACHED));
        assertThat(portionsLeft()).isZero();
    }

    @Test
    void linesOfSameItemAreCountedTogether() {
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 3);

        assertThatThrownBy(() -> orderService.createOrder(new CreateOrderRequest(outlet.getId(), "pos", "dine_in",
                null, null, null, null, List.of(line(2), line(2))), null, null, null))
                .isInstanceOf(ApiException.class);

        assertThat(portionsLeft()).isEqualTo(3);
    }

    @Test
    void modifyingAnOrderMovesOnlyTheDifference() {
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 5);
        UUID id = order(4);

        modify(id, 5);
        assertThat(portionsLeft()).isZero();

        modify(id, 1);
        assertThat(portionsLeft()).isEqualTo(4);

        assertThatThrownBy(() -> modify(id, 6)).isInstanceOf(ApiException.class);
        assertThat(portionsLeft()).isEqualTo(4);
    }

    @Test
    void ordersTakenBeforeTheCapDoNotGiveBackPortions() {
        UUID uncappedOrder = order(2);
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 1);
        order(1);

        voidOrder(uncappedOrder);

        assertThat(portionsLeft()).isZero();
    }

    @Test
    void voidBeforeCookingReturnsPortionsButVoidAfterDoesNot() {
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 5);
        UUID waiting = order(2);
        UUID cooking = order(1);
        jdbc.update("UPDATE orders SET status = 'preparing' WHERE id = ?", cooking);

        voidOrder(waiting);
        voidOrder(cooking);

        assertThat(portionsLeft()).isEqualTo(4);
    }

    @Test
    void staleUnpaidOrderExpiresAndReturnsPortions() {
        dailyStockService.setPortionsLeft(outlet.getId(), special.getId(), 5);
        UUID stale = order(2);
        UUID fresh = order(1);
        jdbc.update("UPDATE orders SET updated_at = now() - interval '1 hour' WHERE id = ?", stale);

        expiryJob.expireUnpaidOrders();

        assertThat(orderMapper.selectById(stale).getStatus()).isEqualTo("cancelled");
        assertThat(orderMapper.selectById(fresh).getStatus()).isEqualTo("pending_payment");
        assertThat(portionsLeft()).isEqualTo(4);
    }

    @Test
    void staleUnpaidOrderWithoutCappedItemsIsKept() {
        UUID held = order(2);
        jdbc.update("UPDATE orders SET updated_at = now() - interval '1 hour' WHERE id = ?", held);

        expiryJob.expireUnpaidOrders();

        assertThat(orderMapper.selectById(held).getStatus()).isEqualTo("pending_payment");
    }

    @Test
    void managerSetsAndRemovesCapButStaffCannot() throws Exception {
        String url = "/api/v1/admin/outlets/" + outlet.getId() + "/menu-items/" + special.getId() + "/daily-cap";
        Staff manager = staff("manager");
        Staff barista = staff("barista");

        mockMvc.perform(put(url).contentType(MediaType.APPLICATION_JSON).content("{\"portionsLeft\":7}")
                        .header("Authorization", "Bearer " + mintJwt(barista.getAuthUserId(), barista.getEmail())))
                .andExpect(status().isForbidden());
        mockMvc.perform(put(url).contentType(MediaType.APPLICATION_JSON).content("{\"portionsLeft\":-1}")
                        .header("Authorization", "Bearer " + mintJwt(manager.getAuthUserId(), manager.getEmail())))
                .andExpect(status().isBadRequest());
        mockMvc.perform(put(url).contentType(MediaType.APPLICATION_JSON).content("{\"portionsLeft\":7}")
                        .header("Authorization", "Bearer " + mintJwt(manager.getAuthUserId(), manager.getEmail())))
                .andExpect(status().isOk());
        assertThat(portionsLeft()).isEqualTo(7);

        order(1);
        mockMvc.perform(delete(url)
                        .header("Authorization", "Bearer " + mintJwt(manager.getAuthUserId(), manager.getEmail())))
                .andExpect(status().isOk());
        assertThat(portionsLeft()).isNull();
    }

    private OrderLineRequest line(int qty) {
        return new OrderLineRequest(special.getId(), qty, null, null);
    }

    private UUID order(int qty) {
        return orderService.createOrder(new CreateOrderRequest(outlet.getId(), "pos", "dine_in",
                null, null, null, null, List.of(line(qty))), null, null, null).order().getId();
    }

    private void modify(UUID orderId, int qty) {
        orderService.modifyOrder(orderId, new ModifyOrderRequest(null, null, null, List.of(line(qty))));
    }

    private void voidOrder(UUID orderId) {
        staff("manager");
        orderService.voidOrder(orderId, new VoidOrderRequest("654321", "test"));
    }

    private Integer portionsLeft() {
        return menuService.getOutletMenu(outlet.getId()).categories().stream()
                .flatMap(c -> c.items().stream())
                .filter(i -> i.id().equals(special.getId()))
                .findFirst().orElseThrow()
                .portionsLeft();
    }

    private Outlet outlet() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String code = "DC" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        Outlet o = new Outlet();
        o.setId(UUID.randomUUID());
        o.setCode(code);
        o.setName("Cap " + code);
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

    private MenuItem menuItem() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String sku = "DC-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        MenuCategory c = new MenuCategory();
        c.setId(UUID.randomUUID());
        c.setName(sku);
        c.setStation("kitchen");
        c.setSortOrder(0);
        c.setIsActive(true);
        c.setCreatedAt(now);
        c.setUpdatedAt(now);
        categoryMapper.insert(c);

        MenuItem m = new MenuItem();
        m.setId(UUID.randomUUID());
        m.setCategoryId(c.getId());
        m.setSku(sku);
        m.setName("Special " + sku);
        m.setBasePrice(new BigDecimal("50000.00"));
        m.setSortOrder(0);
        m.setIsActive(true);
        m.setCreatedAt(now);
        m.setUpdatedAt(now);
        itemMapper.insert(m);
        return m;
    }

    private Staff staff(String role) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        Staff s = new Staff();
        s.setId(UUID.randomUUID());
        s.setAuthUserId(UUID.randomUUID());
        s.setOutletId(outlet.getId());
        s.setFullName(role + " " + suffix);
        s.setEmail(role + "." + suffix + "@ramu.test");
        s.setRole(role);
        s.setPayType("monthly");
        s.setPayRate(new BigDecimal("5000000.00"));
        s.setPinHash(passwordEncoder.encode("654321"));
        s.setIsActive(true);
        s.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        staffMapper.insert(s);
        return s;
    }
}
