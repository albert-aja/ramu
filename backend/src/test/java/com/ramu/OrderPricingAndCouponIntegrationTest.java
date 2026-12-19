package com.ramu;

import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.CustomerCoupon;
import com.ramu.modules.loyalty.entity.Reward;
import com.ramu.modules.loyalty.mapper.CustomerCouponMapper;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.loyalty.mapper.RewardMapper;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.mapper.*;
import com.ramu.modules.orders.dto.OrderDtos.CreateOrderRequest;
import com.ramu.modules.orders.dto.OrderDtos.OrderDetailResponse;
import com.ramu.modules.orders.dto.OrderDtos.OrderLineRequest;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;

class OrderPricingAndCouponIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private OutletMapper outletMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private ModifierOptionMapper modifierMapper;
    @Autowired private MenuItemModifierLinkMapper linkMapper;
    @Autowired private OutletMenuAvailabilityMapper availabilityMapper;
    @Autowired private CustomerMapper customerMapper;
    @Autowired private RewardMapper rewardMapper;
    @Autowired private CustomerCouponMapper couponMapper;
    @Autowired private OrderService orderService;

    @Test
    void computesServerSidePricingWithOverrideModifiersCouponAndSnapshots() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("T" + suffix);
        outlet.setName("Test Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.1100"));
        outlet.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        outlet.setIsActive(true);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);

        MenuCategory cat = new MenuCategory();
        cat.setId(UUID.randomUUID());
        cat.setName("Coffee " + suffix);
        cat.setStation("bar");
        cat.setSortOrder(1);
        cat.setIsActive(true);
        cat.setCreatedAt(now);
        cat.setUpdatedAt(now);
        categoryMapper.insert(cat);

        MenuItem latte = new MenuItem();
        latte.setId(UUID.randomUUID());
        latte.setCategoryId(cat.getId());
        latte.setSku("LATTE-" + suffix);
        latte.setName("Latte");
        latte.setBasePrice(new BigDecimal("40000.00"));
        latte.setSortOrder(1);
        latte.setIsActive(true);
        latte.setCreatedAt(now);
        latte.setUpdatedAt(now);
        itemMapper.insert(latte);

        // Outlet price override: 45000 instead of 40000
        OutletMenuAvailability avail = new OutletMenuAvailability();
        avail.setId(UUID.randomUUID());
        avail.setOutletId(outlet.getId());
        avail.setMenuItemId(latte.getId());
        avail.setIsAvailable(true);
        avail.setPriceOverride(new BigDecimal("45000.00"));
        avail.setUpdatedAt(now);
        availabilityMapper.insert(avail);

        ModifierOption oat = new ModifierOption();
        oat.setId(UUID.randomUUID());
        oat.setGroupName("milk");
        oat.setName("Oat Milk");
        oat.setPriceDelta(new BigDecimal("8000.00"));
        oat.setSortOrder(1);
        oat.setIsActive(true);
        oat.setCreatedAt(now);
        oat.setUpdatedAt(now);
        modifierMapper.insert(oat);

        MenuItemModifierLink link = new MenuItemModifierLink();
        link.setId(UUID.randomUUID());
        link.setMenuItemId(latte.getId());
        link.setModifierOptionId(oat.getId());
        linkMapper.insert(link);

        Customer customer = new Customer();
        customer.setId(UUID.randomUUID());
        customer.setAuthUserId(UUID.randomUUID());
        customer.setFullName("Budi");
        customer.setPointsBalance(50L);
        customer.setVersion(0);
        customer.setCreatedAt(now);
        customer.setUpdatedAt(now);
        customerMapper.insert(customer);

        Reward reward = new Reward();
        reward.setId(UUID.randomUUID());
        reward.setCode("RW-" + suffix);
        reward.setName("10k Off");
        reward.setRewardType("discount_coupon");
        reward.setPointsCost(20L);
        reward.setDiscountType("fixed");
        reward.setDiscountValue(new BigDecimal("10000.00"));
        reward.setValidDays(30);
        reward.setIsActive(true);
        reward.setVersion(0);
        reward.setCreatedAt(now);
        reward.setUpdatedAt(now);
        rewardMapper.insert(reward);

        CustomerCoupon coupon = new CustomerCoupon();
        coupon.setId(UUID.randomUUID());
        coupon.setCode("CPN-" + suffix);
        coupon.setCustomerId(customer.getId());
        coupon.setRewardId(reward.getId());
        coupon.setRewardType("discount_coupon");
        coupon.setDiscountType("fixed");
        coupon.setDiscountValue(new BigDecimal("10000.00"));
        coupon.setStatus("available");
        coupon.setExpiresAt(now.plusDays(7));
        coupon.setCreatedAt(now);
        coupon.setUpdatedAt(now);
        couponMapper.insert(coupon);

        // qty 2 * (45000 + 8000) = 106000 subtotal
        // discount = 10000 -> taxable = 96000
        // tax (11%) = 10560 -> total = 106560
        String idempKey = "ord-" + suffix;
        CreateOrderRequest req = new CreateOrderRequest(
                outlet.getId(), "mobile_app", "pickup", customer.getId(), null, coupon.getCode(), "extra ice",
                List.of(new OrderLineRequest(latte.getId(), 2, List.of(oat.getId()), "no foam"))
        );

        OrderDetailResponse created = orderService.createOrder(req, idempKey, customer.getId(), null);
        assertThat(created.order().getSubtotalAmount()).isEqualByComparingTo("106000.00");
        assertThat(created.order().getDiscountAmount()).isEqualByComparingTo("10000.00");
        assertThat(created.order().getTaxAmount()).isEqualByComparingTo("10560.00");
        assertThat(created.order().getTotalAmount()).isEqualByComparingTo("106560.00");
        assertThat(created.items()).hasSize(1);
        assertThat(created.items().get(0).item().getUnitPrice()).isEqualByComparingTo("45000.00");
        assertThat(created.items().get(0).item().getModifierTotal()).isEqualByComparingTo("8000.00");
        assertThat(created.items().get(0).modifiers().get(0).getModifierName()).isEqualTo("Oat Milk");

        // Idempotency replay returns identical order id & display code
        OrderDetailResponse replayed = orderService.createOrder(req, idempKey, customer.getId(), null);
        assertThat(replayed.order().getId()).isEqualTo(created.order().getId());

        // Coupon is now used
        assertThat(couponMapper.selectById(coupon.getId()).getStatus()).isEqualTo("used");

        // Marking item 86 rejects new orders
        avail.setIsAvailable(false);
        availabilityMapper.updateById(avail);
        CreateOrderRequest blockedReq = new CreateOrderRequest(
                outlet.getId(), "pos", "dine_in", null, null, null, null,
                List.of(new OrderLineRequest(latte.getId(), 1, List.of(), null))
        );
        assertThatThrownBy(() -> orderService.createOrder(blockedReq, null, null, null))
                .isInstanceOf(ApiException.class)
                .extracting(e -> ((ApiException) e).getErrorCode())
                .isEqualTo(ErrorCode.ITEM_UNAVAILABLE);
    }
}
