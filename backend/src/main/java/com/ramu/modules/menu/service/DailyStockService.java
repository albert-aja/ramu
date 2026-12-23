package com.ramu.modules.menu.service;

import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.menu.mapper.DailyStockMapper;
import com.ramu.modules.menu.mapper.PortionsLeftRow;
import com.ramu.modules.orders.entity.OrderItem;
import com.ramu.modules.outlets.service.OutletService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.*;
import java.util.stream.Collectors;

/** Daily portion cap for limited specials. An item without a cap row is unlimited. */
@Service
@RequiredArgsConstructor
public class DailyStockService {

    private final DailyStockMapper mapper;
    private final OutletService outletService;

    /**
     * Gives back what the {@code released} lines took and takes portions for the {@code wanted} lines,
     * stamping them with the cap row used. Items are processed in id order so two orders never deadlock.
     * Must run inside the order's transaction: a sold-out item rolls the whole order back.
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public void exchange(UUID outletId, LocalDate businessDate, List<OrderItem> released, List<OrderItem> wanted) {
        Map<UUID, List<OrderItem>> releasedByItem = released.stream()
                .filter(i -> i.getDailyStockId() != null)
                .collect(Collectors.groupingBy(OrderItem::getMenuItemId));
        Map<UUID, List<OrderItem>> wantedByItem = wanted.stream()
                .collect(Collectors.groupingBy(OrderItem::getMenuItemId));
        SortedSet<UUID> menuItemIds = new TreeSet<>(releasedByItem.keySet());
        menuItemIds.addAll(wantedByItem.keySet());

        for (UUID menuItemId : menuItemIds) {
            for (OrderItem line : releasedByItem.getOrDefault(menuItemId, List.of())) {
                mapper.release(line.getDailyStockId(), line.getQty());
            }
            List<OrderItem> lines = wantedByItem.get(menuItemId);
            if (lines == null) {
                continue;
            }
            int qty = lines.stream().mapToInt(OrderItem::getQty).sum();
            UUID capId = mapper.reserve(outletId, menuItemId, businessDate, qty);
            if (capId == null && mapper.countCaps(outletId, menuItemId, businessDate) > 0) {
                throw ApiException.conflict(ErrorCode.DAILY_LIMIT_REACHED,
                        "Not enough portions left today: " + lines.get(0).getItemName());
            }
            lines.forEach(line -> line.setDailyStockId(capId));
        }
    }

    public void setPortionsLeft(UUID outletId, UUID menuItemId, int portionsLeft) {
        mapper.setPortionsLeft(outletId, menuItemId, today(outletId), portionsLeft);
    }

    public void removeCap(UUID outletId, UUID menuItemId) {
        mapper.deleteCap(outletId, menuItemId, today(outletId));
    }

    /** Portions left today, only for capped items. */
    public Map<UUID, Integer> portionsLeftToday(UUID outletId) {
        return mapper.portionsLeft(outletId, today(outletId)).stream()
                .collect(Collectors.toMap(
                        PortionsLeftRow::getMenuItemId,
                        PortionsLeftRow::getPortionsLeft));
    }

    private LocalDate today(UUID outletId) {
        return LocalDate.now(ZoneId.of(outletService.getById(outletId).getTimezone()));
    }
}
