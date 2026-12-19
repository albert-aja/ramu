package com.ramu;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.kds.entity.OrderStatusEvent;
import com.ramu.modules.kds.mapper.OrderStatusEventMapper;
import com.ramu.modules.kds.service.KdsService;
import com.ramu.modules.kds.service.KdsService.KdsStatusUpdateResponse;
import com.ramu.modules.menu.entity.MenuCategory;
import com.ramu.modules.menu.entity.MenuItem;
import com.ramu.modules.menu.mapper.MenuCategoryMapper;
import com.ramu.modules.menu.mapper.MenuItemMapper;
import com.ramu.modules.orders.dto.OrderDtos.CreateOrderRequest;
import com.ramu.modules.orders.dto.OrderDtos.OrderDetailResponse;
import com.ramu.modules.orders.dto.OrderDtos.OrderLineRequest;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import com.ramu.modules.payments.service.PaymentService;
import com.ramu.modules.payments.service.PaymentService.CapturePaymentRequest;
import com.ramu.modules.payments.service.PaymentService.PaymentLegRequest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;

class KdsRollupIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private OutletMapper outletMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private OrderService orderService;
    @Autowired private PaymentService paymentService;
    @Autowired private KdsService kdsService;
    @Autowired private OrderMapper orderMapper;
    @Autowired private OrderStatusEventMapper eventMapper;

    @Test
    void rollsUpParentOrderToReadyOnlyAfterEveryStationItemIsReady() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("K" + suffix);
        outlet.setName("KDS Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.0000"));
        outlet.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        outlet.setIsActive(true);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);

        MenuCategory barCat = new MenuCategory();
        barCat.setId(UUID.randomUUID());
        barCat.setName("Bar " + suffix);
        barCat.setStation("bar");
        barCat.setSortOrder(1);
        barCat.setIsActive(true);
        barCat.setCreatedAt(now);
        barCat.setUpdatedAt(now);
        categoryMapper.insert(barCat);

        MenuCategory kitchenCat = new MenuCategory();
        kitchenCat.setId(UUID.randomUUID());
        kitchenCat.setName("Kitchen " + suffix);
        kitchenCat.setStation("kitchen");
        kitchenCat.setSortOrder(2);
        kitchenCat.setIsActive(true);
        kitchenCat.setCreatedAt(now);
        kitchenCat.setUpdatedAt(now);
        categoryMapper.insert(kitchenCat);

        MenuItem coffee = new MenuItem();
        coffee.setId(UUID.randomUUID());
        coffee.setCategoryId(barCat.getId());
        coffee.setSku("KBAR-" + suffix);
        coffee.setName("Americano");
        coffee.setBasePrice(new BigDecimal("30000.00"));
        coffee.setSortOrder(1);
        coffee.setIsActive(true);
        coffee.setCreatedAt(now);
        coffee.setUpdatedAt(now);
        itemMapper.insert(coffee);

        MenuItem pastry = new MenuItem();
        pastry.setId(UUID.randomUUID());
        pastry.setCategoryId(kitchenCat.getId());
        pastry.setSku("KKIT-" + suffix);
        pastry.setName("Croissant");
        pastry.setBasePrice(new BigDecimal("25000.00"));
        pastry.setSortOrder(1);
        pastry.setIsActive(true);
        pastry.setCreatedAt(now);
        pastry.setUpdatedAt(now);
        itemMapper.insert(pastry);

        OrderDetailResponse orderRes = orderService.createOrder(
                new CreateOrderRequest(outlet.getId(), "pos", "pickup", null, null, null, null, List.of(
                        new OrderLineRequest(coffee.getId(), 1, List.of(), null),
                        new OrderLineRequest(pastry.getId(), 1, List.of(), null)
                )),
                "kds-ord-" + suffix, null, null
        );
        UUID orderId = orderRes.order().getId();
        paymentService.capturePayment(orderId, "kds-pay-" + suffix,
                new CapturePaymentRequest(null, List.of(new PaymentLegRequest("card", new BigDecimal("55000.00"), "POS-1"))),
                null);

        UUID barItemId = orderRes.items().stream()
                .filter(i -> "bar".equals(i.item().getStation())).findFirst().orElseThrow().item().getId();
        UUID kitchenItemId = orderRes.items().stream()
                .filter(i -> "kitchen".equals(i.item().getStation())).findFirst().orElseThrow().item().getId();

        // Start bar item -> order becomes preparing
        KdsStatusUpdateResponse r1 = kdsService.advanceItemStatus(barItemId, "preparing");
        assertThat(r1.orderStatus()).isEqualTo("preparing");

        // Mark bar item ready while kitchen is still queued -> order stays preparing
        KdsStatusUpdateResponse r2 = kdsService.advanceItemStatus(barItemId, "ready");
        assertThat(r2.orderStatus()).isEqualTo("preparing");
        assertThat(r2.orderPromoted()).isFalse();

        // Mark kitchen item ready -> parent order rolls up to ready & emits event
        KdsStatusUpdateResponse r3 = kdsService.advanceItemStatus(kitchenItemId, "ready");
        assertThat(r3.orderStatus()).isEqualTo("ready");
        assertThat(r3.orderPromoted()).isTrue();
        assertThat(orderMapper.selectById(orderId).getStatus()).isEqualTo("ready");

        assertThat(eventMapper.selectCount(new LambdaQueryWrapper<OrderStatusEvent>()
                .eq(OrderStatusEvent::getOrderId, orderId)
                .eq(OrderStatusEvent::getOrderStatus, "ready")
                .eq(OrderStatusEvent::getEventType, "ORDER_READY"))).isEqualTo(1L);
    }
}
