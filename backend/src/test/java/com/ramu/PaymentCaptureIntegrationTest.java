package com.ramu;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.finance.entity.FinanceLedger;
import com.ramu.modules.finance.mapper.FinanceLedgerMapper;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.inventory.entity.InventoryItem;
import com.ramu.modules.inventory.entity.InventoryMovement;
import com.ramu.modules.inventory.entity.OutletInventory;
import com.ramu.modules.inventory.entity.RecipeItem;
import com.ramu.modules.inventory.mapper.InventoryItemMapper;
import com.ramu.modules.inventory.mapper.InventoryMovementMapper;
import com.ramu.modules.inventory.mapper.OutletInventoryMapper;
import com.ramu.modules.inventory.mapper.RecipeItemMapper;
import com.ramu.modules.kds.entity.OrderStatusEvent;
import com.ramu.modules.kds.mapper.OrderStatusEventMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.LoyaltyLedger;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.loyalty.mapper.LoyaltyLedgerMapper;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.mapper.*;
import com.ramu.modules.orders.dto.OrderDtos.CreateOrderRequest;
import com.ramu.modules.orders.dto.OrderDtos.OrderDetailResponse;
import com.ramu.modules.orders.dto.OrderDtos.OrderLineRequest;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.orders.service.OrderService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import com.ramu.modules.payments.entity.Payment;
import com.ramu.modules.payments.mapper.PaymentMapper;
import com.ramu.modules.payments.service.PaymentService;
import com.ramu.modules.payments.service.PaymentService.CapturePaymentRequest;
import com.ramu.modules.payments.service.PaymentService.PaymentCaptureResponse;
import com.ramu.modules.payments.service.PaymentService.PaymentLegRequest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;

class PaymentCaptureIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private CustomerMapper customerMapper;
    @Autowired private LoyaltyLedgerMapper loyaltyLedgerMapper;
    @Autowired private MenuCategoryMapper categoryMapper;
    @Autowired private MenuItemMapper itemMapper;
    @Autowired private ModifierOptionMapper modifierMapper;
    @Autowired private MenuItemModifierLinkMapper linkMapper;
    @Autowired private InventoryItemMapper invItemMapper;
    @Autowired private OutletInventoryMapper outletInvMapper;
    @Autowired private RecipeItemMapper recipeMapper;
    @Autowired private InventoryMovementMapper movementMapper;
    @Autowired private FinanceLedgerMapper financeMapper;
    @Autowired private PaymentMapper paymentMapper;
    @Autowired private OrderMapper orderMapper;
    @Autowired private OrderStatusEventMapper eventMapper;
    @Autowired private OrderService orderService;
    @Autowired private PaymentService paymentService;

    @Test
    void atomicSplitPaymentCreditsPointsDeductsBaseAndModifierStockAllowsNegativePostsFinanceAndReplaysIdempotently() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        outlet.setCode("P" + suffix);
        outlet.setName("Pay Outlet " + suffix);
        outlet.setTimezone("Asia/Jakarta");
        outlet.setCurrencyCode("IDR");
        outlet.setTaxRate(new BigDecimal("0.1000"));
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
        cashier.setEmail("cashier." + suffix + "@ramu.test");
        cashier.setRole("cashier");
        cashier.setPayType("hourly");
        cashier.setPayRate(new BigDecimal("35000.00"));
        cashier.setIsActive(true);
        cashier.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        cashier.setCreatedAt(now);
        cashier.setUpdatedAt(now);
        staffMapper.insert(cashier);

        Customer customer = new Customer();
        customer.setId(UUID.randomUUID());
        customer.setAuthUserId(UUID.randomUUID());
        customer.setFullName("Sari " + suffix);
        customer.setPointsBalance(10L);
        customer.setVersion(0);
        customer.setCreatedAt(now);
        customer.setUpdatedAt(now);
        customerMapper.insert(customer);

        MenuCategory cat = new MenuCategory();
        cat.setId(UUID.randomUUID());
        cat.setName("Bar " + suffix);
        cat.setStation("bar");
        cat.setSortOrder(1);
        cat.setIsActive(true);
        cat.setCreatedAt(now);
        cat.setUpdatedAt(now);
        categoryMapper.insert(cat);

        MenuItem coffee = new MenuItem();
        coffee.setId(UUID.randomUUID());
        coffee.setCategoryId(cat.getId());
        coffee.setSku("COF-" + suffix);
        coffee.setName("Latte");
        coffee.setBasePrice(new BigDecimal("40000.00"));
        coffee.setSortOrder(1);
        coffee.setIsActive(true);
        coffee.setCreatedAt(now);
        coffee.setUpdatedAt(now);
        itemMapper.insert(coffee);

        ModifierOption extraShot = new ModifierOption();
        extraShot.setId(UUID.randomUUID());
        extraShot.setGroupName("espresso");
        extraShot.setName("Extra Shot");
        extraShot.setPriceDelta(new BigDecimal("10000.00"));
        extraShot.setSortOrder(1);
        extraShot.setIsActive(true);
        extraShot.setCreatedAt(now);
        extraShot.setUpdatedAt(now);
        modifierMapper.insert(extraShot);

        MenuItemModifierLink link = new MenuItemModifierLink();
        link.setId(UUID.randomUUID());
        link.setMenuItemId(coffee.getId());
        link.setModifierOptionId(extraShot.getId());
        linkMapper.insert(link);

        // Intentionally low beans stock (10g) so base (18g) + modifier (9g) = 27g drives qty to -17g!
        InventoryItem beans = new InventoryItem();
        beans.setId(UUID.randomUUID());
        beans.setSku("BEANS-" + suffix);
        beans.setName("Espresso Beans");
        beans.setItemType("ingredient");
        beans.setUnit("g");
        beans.setReorderPoint(new BigDecimal("100.000"));
        beans.setUnitCost(new BigDecimal("0.3000"));
        beans.setIsActive(true);
        beans.setCreatedAt(now);
        beans.setUpdatedAt(now);
        invItemMapper.insert(beans);

        OutletInventory stock = new OutletInventory();
        stock.setId(UUID.randomUUID());
        stock.setOutletId(outlet.getId());
        stock.setInventoryItemId(beans.getId());
        stock.setQtyOnHand(new BigDecimal("10.000"));
        stock.setVersion(0);
        stock.setUpdatedAt(now);
        outletInvMapper.insert(stock);

        RecipeItem baseRec = new RecipeItem();
        baseRec.setId(UUID.randomUUID());
        baseRec.setMenuItemId(coffee.getId());
        baseRec.setInventoryItemId(beans.getId());
        baseRec.setQtyRequired(new BigDecimal("18.000"));
        baseRec.setCreatedAt(now);
        recipeMapper.insert(baseRec);

        RecipeItem modRec = new RecipeItem();
        modRec.setId(UUID.randomUUID());
        modRec.setModifierOptionId(extraShot.getId());
        modRec.setInventoryItemId(beans.getId());
        modRec.setQtyRequired(new BigDecimal("9.000"));
        modRec.setCreatedAt(now);
        recipeMapper.insert(modRec);

        // Subtotal = 50000, tax 10% = 5000, total = 55000 -> earns floor(55000/10000) = 5 pts
        OrderDetailResponse orderRes = orderService.createOrder(
                new CreateOrderRequest(outlet.getId(), "pos", "dine_in", customer.getId(), null, null, null,
                        List.of(new OrderLineRequest(coffee.getId(), 1, List.of(extraShot.getId()), null))),
                "ord-" + suffix, customer.getId(), cashier.getId()
        );
        UUID orderId = orderRes.order().getId();
        assertThat(orderRes.order().getTotalAmount()).isEqualByComparingTo("55000.00");

        String payKey = "pay-" + suffix;
        CapturePaymentRequest payReq = new CapturePaymentRequest(null, List.of(
                new PaymentLegRequest("cash", new BigDecimal("25000.00"), null),
                new PaymentLegRequest("ewallet_qr", new BigDecimal("30000.00"), "QRIS-REF-1")
        ));

        PaymentCaptureResponse res = paymentService.capturePayment(orderId, payKey, payReq, cashier.getId());
        assertThat(res.orderStatus()).isEqualTo("queued");
        assertThat(res.pointsEarned()).isEqualTo(5L);
        assertThat(res.payments()).hasSize(2);
        assertThat(res.lowStockAlerts()).hasSize(1);
        assertThat(res.lowStockAlerts().get(0).qtyAfter()).isEqualByComparingTo("-17.000");

        // Verify persisted side effects
        assertThat(orderMapper.selectById(orderId).getStatus()).isEqualTo("queued");
        assertThat(customerMapper.selectById(customer.getId()).getPointsBalance()).isEqualTo(15L);
        assertThat(loyaltyLedgerMapper.selectCount(new LambdaQueryWrapper<LoyaltyLedger>()
                .eq(LoyaltyLedger::getOrderId, orderId))).isEqualTo(1L);

        OutletInventory updatedStock = outletInvMapper.selectOne(new LambdaQueryWrapper<OutletInventory>()
                .eq(OutletInventory::getOutletId, outlet.getId())
                .eq(OutletInventory::getInventoryItemId, beans.getId()));
        assertThat(updatedStock.getQtyOnHand()).isEqualByComparingTo("-17.000");

        assertThat(movementMapper.selectCount(new LambdaQueryWrapper<InventoryMovement>()
                .eq(InventoryMovement::getReferenceId, orderId)
                .eq(InventoryMovement::getMovementType, "sale_deduct"))).isEqualTo(1L);

        List<FinanceLedger> ledger = financeMapper.selectList(new LambdaQueryWrapper<FinanceLedger>()
                .eq(FinanceLedger::getReferenceId, orderId));
        assertThat(ledger).hasSize(1);
        assertThat(ledger.get(0).getEntryType()).isEqualTo("income");
        assertThat(ledger.get(0).getCategory()).isEqualTo("sales");
        assertThat(ledger.get(0).getAmount()).isEqualByComparingTo("55000.00");

        assertThat(eventMapper.selectCount(new LambdaQueryWrapper<OrderStatusEvent>()
                .eq(OrderStatusEvent::getOrderId, orderId)
                .eq(OrderStatusEvent::getOrderStatus, "queued"))).isEqualTo(1L);

        // Idempotent replay returns original result and does NOT duplicate any side effect
        PaymentCaptureResponse replay = paymentService.capturePayment(orderId, payKey, payReq, cashier.getId());
        assertThat(replay.orderId()).isEqualTo(orderId);
        assertThat(paymentMapper.selectCount(new LambdaQueryWrapper<Payment>()
                .eq(Payment::getOrderId, orderId))).isEqualTo(2L);
        assertThat(customerMapper.selectById(customer.getId()).getPointsBalance()).isEqualTo(15L);
        assertThat(financeMapper.selectCount(new LambdaQueryWrapper<FinanceLedger>()
                .eq(FinanceLedger::getReferenceId, orderId))).isEqualTo(1L);
    }
}
