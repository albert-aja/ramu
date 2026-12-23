package com.ramu;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.inventory.dto.InventoryRequests.PoLineRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.PurchaseOrderRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.StockTransferRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.TransferLineRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.WasteRequest;
import com.ramu.modules.inventory.entity.InventoryItem;
import com.ramu.modules.inventory.entity.OutletInventory;
import com.ramu.modules.inventory.entity.Supplier;
import com.ramu.modules.inventory.mapper.InventoryItemMapper;
import com.ramu.modules.inventory.mapper.OutletInventoryMapper;
import com.ramu.modules.inventory.mapper.SupplierMapper;
import com.ramu.modules.inventory.service.InventoryService;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.assertj.core.api.Assertions.assertThat;

class StockRaceIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final int THREADS = 8;

    @Autowired private OutletMapper outletMapper;
    @Autowired private InventoryItemMapper itemMapper;
    @Autowired private OutletInventoryMapper stockMapper;
    @Autowired private SupplierMapper supplierMapper;
    @Autowired private InventoryService inventoryService;

    @Test
    void parallelPurchaseOrderReceiveAddsStockOnce() throws Exception {
        Outlet outlet = outlet();
        InventoryItem item = item();
        var po = inventoryService.createPurchaseOrder(new PurchaseOrderRequest(outlet.getId(), supplier().getId(), null,
                List.of(new PoLineRequest(item.getId(), new BigDecimal("100.000"), BigDecimal.ONE))), null);
        // Stock row exists up front, so only the status check is under race here
        inventoryService.logWaste(new WasteRequest(outlet.getId(), item.getId(), BigDecimal.ONE, "seed"), null, "IDR");

        int wins = race(() -> inventoryService.receivePurchaseOrder(po.getId(), null, "IDR"));

        assertThat(wins).isEqualTo(1);
        assertThat(onHand(outlet, item)).isEqualByComparingTo("99.000");
    }

    @Test
    void parallelTransferShipAndReceiveMoveStockOnce() throws Exception {
        Outlet from = outlet();
        Outlet to = outlet();
        InventoryItem item = item();
        inventoryService.logWaste(new WasteRequest(from.getId(), item.getId(), BigDecimal.ONE, "seed"), null, "IDR");
        inventoryService.logWaste(new WasteRequest(to.getId(), item.getId(), BigDecimal.ONE, "seed"), null, "IDR");
        var transfer = inventoryService.createStockTransfer(new StockTransferRequest(from.getId(), to.getId(), null,
                List.of(new TransferLineRequest(item.getId(), new BigDecimal("10.000")))), null);

        assertThat(race(() -> inventoryService.shipStockTransfer(transfer.getId(), null))).isEqualTo(1);
        assertThat(race(() -> inventoryService.receiveStockTransfer(transfer.getId(), null))).isEqualTo(1);

        assertThat(onHand(from, item)).isEqualByComparingTo("-11.000");
        assertThat(onHand(to, item)).isEqualByComparingTo("9.000");
    }

    @Test
    void parallelFirstEverMovementsForAnItemAllApply() throws Exception {
        Outlet outlet = outlet();
        InventoryItem item = item();

        int wins = race(() -> inventoryService.logWaste(
                new WasteRequest(outlet.getId(), item.getId(), BigDecimal.ONE, "race"), null, "IDR"));

        assertThat(wins).isEqualTo(THREADS);
        assertThat(onHand(outlet, item)).isEqualByComparingTo("-8.000");
    }

    private int race(Callable<?> action) throws Exception {
        ExecutorService pool = Executors.newFixedThreadPool(THREADS);
        CountDownLatch start = new CountDownLatch(1);
        List<Future<?>> futures = new ArrayList<>();
        for (int i = 0; i < THREADS; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                return action.call();
            }));
        }
        start.countDown();
        int wins = 0;
        for (Future<?> f : futures) {
            try {
                f.get(30, TimeUnit.SECONDS);
                wins++;
            } catch (ExecutionException ignored) {
                // losers are expected to be rejected
            }
        }
        pool.shutdown();
        return wins;
    }

    private BigDecimal onHand(Outlet outlet, InventoryItem item) {
        return stockMapper.selectOne(new LambdaQueryWrapper<OutletInventory>()
                .eq(OutletInventory::getOutletId, outlet.getId())
                .eq(OutletInventory::getInventoryItemId, item.getId())).getQtyOnHand();
    }

    private Outlet outlet() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String code = "RC" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        Outlet o = new Outlet();
        o.setId(UUID.randomUUID());
        o.setCode(code);
        o.setName("Race " + code);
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

    private InventoryItem item() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String sku = "RC-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        InventoryItem it = new InventoryItem();
        it.setId(UUID.randomUUID());
        it.setSku(sku);
        it.setName(sku);
        it.setItemType("ingredient");
        it.setUnit("g");
        it.setReorderPoint(BigDecimal.ZERO);
        it.setUnitCost(BigDecimal.ONE);
        it.setIsActive(true);
        it.setCreatedAt(now);
        it.setUpdatedAt(now);
        itemMapper.insert(it);
        return it;
    }

    private Supplier supplier() {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Supplier s = new Supplier();
        s.setId(UUID.randomUUID());
        s.setName("Race " + UUID.randomUUID().toString().substring(0, 6));
        s.setIsActive(true);
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        supplierMapper.insert(s);
        return s;
    }
}
