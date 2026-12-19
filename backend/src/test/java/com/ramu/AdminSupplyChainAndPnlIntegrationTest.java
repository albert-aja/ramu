package com.ramu;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.inventory.dto.InventoryRequests.PoLineRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.PurchaseOrderRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.StockTransferRequest;
import com.ramu.modules.inventory.dto.InventoryRequests.TransferLineRequest;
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
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class AdminSupplyChainAndPnlIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private OutletMapper outletMapper;
    @Autowired private StaffMapper staffMapper;
    @Autowired private InventoryItemMapper invItemMapper;
    @Autowired private OutletInventoryMapper outletInvMapper;
    @Autowired private SupplierMapper supplierMapper;
    @Autowired private InventoryService inventoryService;

    @Test
    void poReceiveUpdatesStockAndPnlAndTransferMovesStockAcrossOutlets() throws Exception {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        Outlet outletA = createOutlet("SA" + suffix, "Outlet A " + suffix, now);
        Outlet outletB = createOutlet("SB" + suffix, "Outlet B " + suffix, now);

        Staff owner = new Staff();
        owner.setId(UUID.randomUUID());
        owner.setAuthUserId(UUID.randomUUID());
        owner.setOutletId(null);
        owner.setFullName("Owner " + suffix);
        owner.setEmail("owner." + suffix + "@ramu.test");
        owner.setRole("owner");
        owner.setPayType("monthly");
        owner.setPayRate(new BigDecimal("25000000.00"));
        owner.setIsActive(true);
        owner.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        owner.setCreatedAt(now);
        owner.setUpdatedAt(now);
        staffMapper.insert(owner);

        InventoryItem beans = new InventoryItem();
        beans.setId(UUID.randomUUID());
        beans.setSku("SC-BEANS-" + suffix);
        beans.setName("Single Origin " + suffix);
        beans.setItemType("ingredient");
        beans.setUnit("g");
        beans.setReorderPoint(new BigDecimal("200.000"));
        beans.setUnitCost(new BigDecimal("0.5000"));
        beans.setIsActive(true);
        beans.setCreatedAt(now);
        beans.setUpdatedAt(now);
        invItemMapper.insert(beans);

        Supplier supplier = new Supplier();
        supplier.setId(UUID.randomUUID());
        supplier.setName("Roaster " + suffix);
        supplier.setIsActive(true);
        supplier.setCreatedAt(now);
        supplier.setUpdatedAt(now);
        supplierMapper.insert(supplier);

        // 1. Create & receive PO for 1000g @ 0.5000 = 500.00
        var po = inventoryService.createPurchaseOrder(
                new PurchaseOrderRequest(outletA.getId(), supplier.getId(), "Initial order",
                        List.of(new PoLineRequest(beans.getId(), new BigDecimal("1000.000"), new BigDecimal("0.5000")))),
                owner.getId()
        );
        inventoryService.receivePurchaseOrder(po.getId(), owner.getId(), "IDR");

        OutletInventory stockA = outletInvMapper.selectOne(new LambdaQueryWrapper<OutletInventory>()
                .eq(OutletInventory::getOutletId, outletA.getId())
                .eq(OutletInventory::getInventoryItemId, beans.getId()));
        assertThat(stockA.getQtyOnHand()).isEqualByComparingTo("1000.000");

        // 2. Inter-outlet transfer 300g A -> B
        var transfer = inventoryService.createStockTransfer(
                new StockTransferRequest(outletA.getId(), outletB.getId(), "Restock B",
                        List.of(new TransferLineRequest(beans.getId(), new BigDecimal("300.000")))),
                owner.getId()
        );
        inventoryService.shipStockTransfer(transfer.getId(), owner.getId());
        inventoryService.receiveStockTransfer(transfer.getId(), owner.getId());

        stockA = outletInvMapper.selectOne(new LambdaQueryWrapper<OutletInventory>()
                .eq(OutletInventory::getOutletId, outletA.getId())
                .eq(OutletInventory::getInventoryItemId, beans.getId()));
        OutletInventory stockB = outletInvMapper.selectOne(new LambdaQueryWrapper<OutletInventory>()
                .eq(OutletInventory::getOutletId, outletB.getId())
                .eq(OutletInventory::getInventoryItemId, beans.getId()));
        assertThat(stockA.getQtyOnHand()).isEqualByComparingTo("700.000");
        assertThat(stockB.getQtyOnHand()).isEqualByComparingTo("300.000");

        // 3. Verify GET list endpoints + P&L summary
        String jwt = mintJwt(owner.getAuthUserId(), owner.getEmail());
        String today = LocalDate.now(ZoneOffset.UTC).toString();

        mockMvc.perform(get("/api/v1/admin/purchase-orders")
                        .param("outletId", outletA.getId().toString())
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[*].id", hasItem(po.getId().toString())));

        mockMvc.perform(get("/api/v1/admin/stock-transfers")
                        .param("outletId", outletB.getId().toString())
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[*].id", hasItem(transfer.getId().toString())));

        mockMvc.perform(get("/api/v1/admin/finance/pnl")
                        .param("outletId", outletA.getId().toString())
                        .param("fromDate", today)
                        .param("toDate", today)
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalExpense").value(500.0));
    }

    private Outlet createOutlet(String code, String name, OffsetDateTime now) {
        Outlet o = new Outlet();
        o.setId(UUID.randomUUID());
        o.setCode(code);
        o.setName(name);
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
}
