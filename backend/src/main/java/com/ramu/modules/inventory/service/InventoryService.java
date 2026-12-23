package com.ramu.modules.inventory.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.common.MoneyUtils;
import com.ramu.modules.audit.service.AuditService;
import com.ramu.modules.finance.service.FinanceService;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.service.ManagerPinService;
import com.ramu.modules.inventory.dto.InventoryRequests.*;
import com.ramu.modules.inventory.entity.*;
import com.ramu.modules.inventory.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class InventoryService {

    private final InventoryItemMapper itemMapper;
    private final OutletInventoryMapper outletInventoryMapper;
    private final RecipeItemMapper recipeItemMapper;
    private final InventoryMovementMapper movementMapper;
    private final SupplierMapper supplierMapper;
    private final PurchaseOrderMapper poMapper;
    private final PurchaseOrderItemMapper poItemMapper;
    private final StockTransferMapper transferMapper;
    private final StockTransferItemMapper transferItemMapper;
    private final FinanceService financeService;
    private final ManagerPinService managerPinService;
    private final AuditService auditService;

    public List<InventoryItem> listItems() {
        return itemMapper.selectList(new LambdaQueryWrapper<InventoryItem>().orderByAsc(InventoryItem::getName));
    }

    public InventoryItem createItem(InventoryItemRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        InventoryItem it = new InventoryItem();
        it.setId(UUID.randomUUID());
        applyItem(it, req);
        it.setCreatedAt(now);
        it.setUpdatedAt(now);
        itemMapper.insert(it);
        return it;
    }

    public InventoryItem updateItem(UUID id, InventoryItemRequest req) {
        InventoryItem it = requireItem(id);
        applyItem(it, req);
        it.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        itemMapper.updateById(it);
        return it;
    }

    public RecipeItem createRecipeItem(RecipeItemRequest req) {
        boolean hasMenu = req.menuItemId() != null;
        boolean hasMod = req.modifierOptionId() != null;
        if (hasMenu == hasMod) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR,
                    "Specify exactly one of menuItemId or modifierOptionId");
        }
        RecipeItem r = new RecipeItem();
        r.setId(UUID.randomUUID());
        r.setMenuItemId(req.menuItemId());
        r.setModifierOptionId(req.modifierOptionId());
        r.setInventoryItemId(req.inventoryItemId());
        r.setQtyRequired(MoneyUtils.scaleQty(req.qtyRequired()));
        r.setCreatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        recipeItemMapper.insert(r);
        return r;
    }

    public List<RecipeItem> listRecipes(UUID menuItemId, UUID modifierOptionId) {
        return recipeItemMapper.selectList(new LambdaQueryWrapper<RecipeItem>()
                .eq(menuItemId != null, RecipeItem::getMenuItemId, menuItemId)
                .eq(modifierOptionId != null, RecipeItem::getModifierOptionId, modifierOptionId));
    }

    public void deleteRecipeItem(UUID id) {
        recipeItemMapper.deleteById(id);
    }

    public List<PurchaseOrder> listPurchaseOrders(UUID outletId) {
        return poMapper.selectList(new LambdaQueryWrapper<PurchaseOrder>()
                .eq(outletId != null, PurchaseOrder::getOutletId, outletId)
                .orderByDesc(PurchaseOrder::getCreatedAt));
    }

    public List<StockTransfer> listStockTransfers(UUID outletId) {
        return transferMapper.selectList(new LambdaQueryWrapper<StockTransfer>()
                .and(outletId != null, w -> w.eq(StockTransfer::getFromOutletId, outletId)
                        .or().eq(StockTransfer::getToOutletId, outletId))
                .orderByDesc(StockTransfer::getCreatedAt));
    }

    public List<OutletStockView> getOutletStock(UUID outletId) {
        List<InventoryItem> items = listItems();
        Map<UUID, OutletInventory> stockByItem = outletInventoryMapper.selectList(
                        new LambdaQueryWrapper<OutletInventory>().eq(OutletInventory::getOutletId, outletId))
                .stream()
                .collect(Collectors.toMap(OutletInventory::getInventoryItemId, s -> s));

        return items.stream().map(it -> {
            OutletInventory st = stockByItem.get(it.getId());
            BigDecimal qty = st != null ? MoneyUtils.scaleQty(st.getQtyOnHand()) : MoneyUtils.zeroQty();
            boolean low = qty.compareTo(MoneyUtils.scaleQty(it.getReorderPoint())) <= 0;
            return new OutletStockView(it.getId(), it.getSku(), it.getName(), it.getItemType(),
                    it.getUnit(), qty, MoneyUtils.scaleQty(it.getReorderPoint()), low);
        }).toList();
    }

    /**
     * Atomically deducts stock for an order. Always locks rows in sorted UUID order
     * to prevent deadlocks. Intentionally allows negative qty_on_hand so rush-hour
     * sales are never blocked. Returns low-stock alerts for items <= reorder_point.
     */
    @Transactional
    public List<LowStockAlert> deductForOrder(UUID outletId, UUID orderId, Map<UUID, BigDecimal> requiredByItem, UUID actorStaffId) {
        if (requiredByItem == null || requiredByItem.isEmpty()) {
            return List.of();
        }
        List<UUID> sortedIds = new ArrayList<>(requiredByItem.keySet());
        sortedIds.sort(Comparator.naturalOrder());

        List<LowStockAlert> alerts = new ArrayList<>();
        for (UUID invItemId : sortedIds) {
            BigDecimal required = MoneyUtils.scaleQty(requiredByItem.get(invItemId));
            if (required.compareTo(BigDecimal.ZERO) <= 0) {
                continue;
            }
            BigDecimal qtyAfter = applyMovement(outletId, invItemId, required.negate(),
                    "sale_deduct", "order", orderId, "Order BOM auto-deduction", actorStaffId);
            InventoryItem item = itemMapper.selectById(invItemId);
            if (item != null && qtyAfter.compareTo(MoneyUtils.scaleQty(item.getReorderPoint())) <= 0) {
                alerts.add(new LowStockAlert(invItemId, item.getSku(), item.getName(),
                        qtyAfter, MoneyUtils.scaleQty(item.getReorderPoint())));
            }
        }
        return alerts;
    }

    @Transactional
    public InventoryMovement logWaste(WasteRequest req, UUID actorStaffId, String currencyCode) {
        InventoryItem item = requireItem(req.inventoryItemId());
        BigDecimal qty = MoneyUtils.scaleQty(req.qty());
        BigDecimal qtyAfter = applyMovement(req.outletId(), req.inventoryItemId(), qty.negate(),
                "waste", "waste", null, req.reason(), actorStaffId);

        BigDecimal wasteCost = MoneyUtils.scaleMoney(qty.multiply(item.getUnitCost()));
        if (wasteCost.compareTo(BigDecimal.ZERO) > 0) {
            financeService.recordEntry(req.outletId(), "expense", "waste", wasteCost,
                    currencyCode, LocalDate.now(ZoneOffset.UTC),
                    "Waste: " + item.getName() + " (" + req.reason() + ")",
                    "inventory_item", item.getId(), actorStaffId);
        }

        return movementMapper.selectOne(new LambdaQueryWrapper<InventoryMovement>()
                .eq(InventoryMovement::getOutletId, req.outletId())
                .eq(InventoryMovement::getInventoryItemId, req.inventoryItemId())
                .eq(InventoryMovement::getMovementType, "waste")
                .eq(InventoryMovement::getQtyAfter, qtyAfter)
                .orderByDesc(InventoryMovement::getCreatedAt)
                .last("LIMIT 1"));
    }

    @Transactional
    public OutletStockView manualAdjustment(ManualAdjustmentRequest req) {
        Staff approver = managerPinService.verifyPin(req.outletId(), req.managerPin());
        InventoryItem item = requireItem(req.inventoryItemId());
        BigDecimal delta = MoneyUtils.scaleQty(req.qtyDelta());
        BigDecimal qtyAfter = applyMovement(req.outletId(), req.inventoryItemId(), delta,
                "adjustment", "manual_adjustment", null, req.reason(), approver.getId());

        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("inventoryItemId", item.getId().toString());
        payload.put("sku", item.getSku());
        payload.put("qtyDelta", delta.toPlainString());
        payload.put("qtyAfter", qtyAfter.toPlainString());
        payload.put("reason", req.reason());
        auditService.record(approver.getId(), req.outletId(), "INVENTORY_MANUAL_ADJUST",
                "outlet_inventory", item.getId(), payload);

        boolean low = qtyAfter.compareTo(MoneyUtils.scaleQty(item.getReorderPoint())) <= 0;
        return new OutletStockView(item.getId(), item.getSku(), item.getName(), item.getItemType(),
                item.getUnit(), qtyAfter, MoneyUtils.scaleQty(item.getReorderPoint()), low);
    }

    public Supplier createSupplier(SupplierRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Supplier s = new Supplier();
        s.setId(UUID.randomUUID());
        s.setName(req.name().trim());
        s.setContactName(req.contactName());
        s.setPhone(req.phone());
        s.setEmail(req.email());
        s.setAddress(req.address());
        s.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        supplierMapper.insert(s);
        return s;
    }

    public List<Supplier> listSuppliers() {
        return supplierMapper.selectList(new LambdaQueryWrapper<Supplier>().orderByAsc(Supplier::getName));
    }

    @Transactional
    public PurchaseOrder createPurchaseOrder(PurchaseOrderRequest req, UUID actorStaffId) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        PurchaseOrder po = new PurchaseOrder();
        po.setId(UUID.randomUUID());
        po.setPoNumber("PO-" + System.currentTimeMillis());
        po.setOutletId(req.outletId());
        po.setSupplierId(req.supplierId());
        po.setStatus("ordered");
        po.setNotes(req.notes());
        po.setOrderedAt(now);
        po.setCreatedByStaffId(actorStaffId);
        po.setCreatedAt(now);
        po.setUpdatedAt(now);

        BigDecimal total = MoneyUtils.zeroMoney();
        List<PurchaseOrderItem> lines = new ArrayList<>();
        for (PoLineRequest line : req.items()) {
            BigDecimal qty = MoneyUtils.scaleQty(line.qtyOrdered());
            BigDecimal cost = MoneyUtils.scaleCost(line.unitCost());
            BigDecimal lineTotal = MoneyUtils.scaleMoney(qty.multiply(cost));
            total = total.add(lineTotal);

            PurchaseOrderItem poi = new PurchaseOrderItem();
            poi.setId(UUID.randomUUID());
            poi.setPurchaseOrderId(po.getId());
            poi.setInventoryItemId(line.inventoryItemId());
            poi.setQtyOrdered(qty);
            poi.setUnitCost(cost);
            poi.setLineTotal(lineTotal);
            lines.add(poi);
        }
        po.setTotalCost(total);
        poMapper.insert(po);
        for (PurchaseOrderItem poi : lines) {
            poItemMapper.insert(poi);
        }
        return po;
    }

    @Transactional
    public PurchaseOrder receivePurchaseOrder(UUID poId, UUID actorStaffId, String currencyCode) {
        // Row lock so parallel receives see the new status instead of adding stock twice
        PurchaseOrder po = poMapper.selectOne(new LambdaQueryWrapper<PurchaseOrder>()
                .eq(PurchaseOrder::getId, poId).last("FOR UPDATE"));
        if (po == null) {
            throw ApiException.notFound("Purchase order not found: " + poId);
        }
        if ("received".equals(po.getStatus()) || "cancelled".equals(po.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "PO cannot be received from status: " + po.getStatus());
        }
        List<PurchaseOrderItem> items = poItemMapper.selectList(
                new LambdaQueryWrapper<PurchaseOrderItem>().eq(PurchaseOrderItem::getPurchaseOrderId, poId));
        items.sort(Comparator.comparing(PurchaseOrderItem::getInventoryItemId));

        for (PurchaseOrderItem poi : items) {
            applyMovement(po.getOutletId(), poi.getInventoryItemId(), poi.getQtyOrdered(),
                    "purchase_in", "purchase_order", po.getId(), "PO received: " + po.getPoNumber(), actorStaffId);
        }

        if (po.getTotalCost().compareTo(BigDecimal.ZERO) > 0) {
            financeService.recordEntry(po.getOutletId(), "expense", "inventory_purchase", po.getTotalCost(),
                    currencyCode, LocalDate.now(ZoneOffset.UTC),
                    "Purchase order " + po.getPoNumber(), "purchase_order", po.getId(), actorStaffId);
        }

        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        po.setStatus("received");
        po.setReceivedAt(now);
        po.setUpdatedAt(now);
        poMapper.updateById(po);
        return po;
    }

    @Transactional
    public StockTransfer createStockTransfer(StockTransferRequest req, UUID actorStaffId) {
        if (req.fromOutletId().equals(req.toOutletId())) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR, "Source and destination outlets must differ");
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        StockTransfer tr = new StockTransfer();
        tr.setId(UUID.randomUUID());
        tr.setTransferNumber("TRF-" + System.currentTimeMillis());
        tr.setFromOutletId(req.fromOutletId());
        tr.setToOutletId(req.toOutletId());
        tr.setStatus("draft");
        tr.setNotes(req.notes());
        tr.setCreatedByStaffId(actorStaffId);
        tr.setCreatedAt(now);
        tr.setUpdatedAt(now);
        transferMapper.insert(tr);

        for (TransferLineRequest line : req.items()) {
            StockTransferItem ti = new StockTransferItem();
            ti.setId(UUID.randomUUID());
            ti.setStockTransferId(tr.getId());
            ti.setInventoryItemId(line.inventoryItemId());
            ti.setQty(MoneyUtils.scaleQty(line.qty()));
            transferItemMapper.insert(ti);
        }
        return tr;
    }

    @Transactional
    public StockTransfer shipStockTransfer(UUID transferId, UUID actorStaffId) {
        StockTransfer tr = requireTransfer(transferId);
        if (!"draft".equals(tr.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Transfer cannot be shipped from status: " + tr.getStatus());
        }
        List<StockTransferItem> items = transferItemMapper.selectList(
                new LambdaQueryWrapper<StockTransferItem>().eq(StockTransferItem::getStockTransferId, transferId));
        items.sort(Comparator.comparing(StockTransferItem::getInventoryItemId));

        for (StockTransferItem ti : items) {
            applyMovement(tr.getFromOutletId(), ti.getInventoryItemId(), ti.getQty().negate(),
                    "transfer_out", "stock_transfer", tr.getId(), "Transfer out: " + tr.getTransferNumber(), actorStaffId);
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        tr.setStatus("in_transit");
        tr.setShippedAt(now);
        tr.setUpdatedAt(now);
        transferMapper.updateById(tr);
        return tr;
    }

    @Transactional
    public StockTransfer receiveStockTransfer(UUID transferId, UUID actorStaffId) {
        StockTransfer tr = requireTransfer(transferId);
        if (!"in_transit".equals(tr.getStatus())) {
            throw ApiException.conflict(ErrorCode.CONFLICT, "Transfer must be in_transit to receive");
        }
        List<StockTransferItem> items = transferItemMapper.selectList(
                new LambdaQueryWrapper<StockTransferItem>().eq(StockTransferItem::getStockTransferId, transferId));
        items.sort(Comparator.comparing(StockTransferItem::getInventoryItemId));

        for (StockTransferItem ti : items) {
            applyMovement(tr.getToOutletId(), ti.getInventoryItemId(), ti.getQty(),
                    "transfer_in", "stock_transfer", tr.getId(), "Transfer in: " + tr.getTransferNumber(), actorStaffId);
        }
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        tr.setStatus("received");
        tr.setReceivedAt(now);
        tr.setUpdatedAt(now);
        transferMapper.updateById(tr);
        return tr;
    }

    private BigDecimal applyMovement(
            UUID outletId,
            UUID inventoryItemId,
            BigDecimal qtyDelta,
            String movementType,
            String refType,
            UUID refId,
            String reason,
            UUID actorStaffId
    ) {
        OutletInventory stock = outletInventoryMapper.selectForUpdate(outletId, inventoryItemId);
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        if (stock == null) {
            stock = new OutletInventory();
            stock.setId(UUID.randomUUID());
            stock.setOutletId(outletId);
            stock.setInventoryItemId(inventoryItemId);
            stock.setQtyOnHand(MoneyUtils.zeroQty());
            stock.setVersion(0);
            stock.setUpdatedAt(now);
            // No row to lock yet: let one concurrent insert win, then everyone locks that row
            outletInventoryMapper.insertIfAbsent(stock);
            stock = outletInventoryMapper.selectForUpdate(outletId, inventoryItemId);
        }

        BigDecimal newQty = MoneyUtils.scaleQty(stock.getQtyOnHand().add(qtyDelta));
        stock.setQtyOnHand(newQty);
        stock.setUpdatedAt(now);
        outletInventoryMapper.updateById(stock);

        InventoryMovement mov = new InventoryMovement();
        mov.setId(UUID.randomUUID());
        mov.setOutletId(outletId);
        mov.setInventoryItemId(inventoryItemId);
        mov.setMovementType(movementType);
        mov.setQtyDelta(MoneyUtils.scaleQty(qtyDelta));
        mov.setQtyAfter(newQty);
        mov.setReferenceType(refType);
        mov.setReferenceId(refId);
        mov.setReason(reason);
        mov.setActorStaffId(actorStaffId);
        mov.setCreatedAt(now);
        movementMapper.insert(mov);

        return newQty;
    }

    private InventoryItem requireItem(UUID id) {
        InventoryItem it = itemMapper.selectById(id);
        if (it == null) {
            throw ApiException.notFound("Inventory item not found: " + id);
        }
        return it;
    }

    private StockTransfer requireTransfer(UUID id) {
        // Row lock so parallel ship/receive calls run one at a time
        StockTransfer tr = transferMapper.selectOne(new LambdaQueryWrapper<StockTransfer>()
                .eq(StockTransfer::getId, id).last("FOR UPDATE"));
        if (tr == null) {
            throw ApiException.notFound("Stock transfer not found: " + id);
        }
        return tr;
    }

    private void applyItem(InventoryItem it, InventoryItemRequest req) {
        it.setSku(req.sku().trim().toUpperCase());
        it.setName(req.name().trim());
        it.setItemType(req.itemType());
        it.setUnit(req.unit());
        it.setReorderPoint(MoneyUtils.scaleQty(req.reorderPoint()));
        it.setUnitCost(MoneyUtils.scaleCost(req.unitCost()));
        it.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
    }
}
