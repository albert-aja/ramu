package com.ramu.modules.kds.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.kds.entity.OrderStatusEvent;
import com.ramu.modules.kds.mapper.OrderStatusEventMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.orders.entity.Order;
import com.ramu.modules.orders.entity.OrderItem;
import com.ramu.modules.orders.entity.OrderItemModifier;
import com.ramu.modules.orders.mapper.OrderItemMapper;
import com.ramu.modules.orders.mapper.OrderItemModifierMapper;
import com.ramu.modules.orders.mapper.OrderMapper;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.service.OutletService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class KdsService {

    private static final Map<String, Set<String>> ALLOWED_TRANSITIONS = Map.of(
            "queued", Set.of("preparing", "ready"),
            "preparing", Set.of("ready"),
            "ready", Set.of("served"),
            "served", Set.of()
    );

    private final OrderMapper orderMapper;
    private final OrderItemMapper orderItemMapper;
    private final OrderItemModifierMapper orderItemModifierMapper;
    private final CustomerMapper customerMapper;
    private final OrderStatusEventMapper eventMapper;
    private final OutletService outletService;

    public OrderStatusEvent publishEvent(Order order, String station, String itemKdsStatus,
                                         String eventType, Map<String, Object> extraPayload) {
        UUID customerAuthUserId = null;
        if (order.getCustomerId() != null) {
            Customer customer = customerMapper.selectById(order.getCustomerId());
            if (customer != null) {
                customerAuthUserId = customer.getAuthUserId();
            }
        }
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("displayCode", order.getDisplayCode());
        payload.put("orderStatus", order.getStatus());
        if (extraPayload != null) {
            payload.putAll(extraPayload);
        }

        OrderStatusEvent event = new OrderStatusEvent();
        event.setId(UUID.randomUUID());
        event.setOutletId(order.getOutletId());
        event.setOrderId(order.getId());
        event.setCustomerAuthUserId(customerAuthUserId);
        event.setDisplayCode(order.getDisplayCode());
        event.setFulfillmentType(order.getFulfillmentType());
        event.setOrderStatus(order.getStatus());
        event.setStation(station);
        event.setItemKdsStatus(itemKdsStatus);
        event.setEventType(eventType);
        event.setPayload(payload);
        event.setCreatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        eventMapper.insert(event);
        return event;
    }

    public List<KdsTicketView> getActiveQueue(UUID outletId, String station) {
        List<Order> orders = orderMapper.selectList(new LambdaQueryWrapper<Order>()
                .eq(Order::getOutletId, outletId)
                .in(Order::getStatus, List.of("queued", "preparing", "ready"))
                .orderByAsc(Order::getPaidAt)
                .orderByAsc(Order::getCreatedAt));
        if (orders.isEmpty()) {
            return List.of();
        }
        List<UUID> orderIds = orders.stream().map(Order::getId).toList();
        List<OrderItem> items = orderItemMapper.selectList(new LambdaQueryWrapper<OrderItem>()
                .in(OrderItem::getOrderId, orderIds)
                .eq(station != null && !station.isBlank(), OrderItem::getStation, station)
                .ne(OrderItem::getKdsStatus, "served")
                .orderByAsc(OrderItem::getCreatedAt));
        if (items.isEmpty()) {
            return List.of();
        }
        List<UUID> itemIds = items.stream().map(OrderItem::getId).toList();
        Map<UUID, List<String>> modsByItem = orderItemModifierMapper.selectList(
                        new LambdaQueryWrapper<OrderItemModifier>().in(OrderItemModifier::getOrderItemId, itemIds))
                .stream()
                .collect(Collectors.groupingBy(
                        OrderItemModifier::getOrderItemId,
                        Collectors.mapping(OrderItemModifier::getModifierName, Collectors.toList())
                ));
        Map<UUID, List<OrderItem>> itemsByOrder = items.stream()
                .collect(Collectors.groupingBy(OrderItem::getOrderId));

        List<KdsTicketView> result = new ArrayList<>();
        for (Order order : orders) {
            List<OrderItem> orderItems = itemsByOrder.get(order.getId());
            if (orderItems == null || orderItems.isEmpty()) {
                continue;
            }
            List<KdsItemView> itemViews = orderItems.stream()
                    .map(it -> new KdsItemView(
                            it.getId(), it.getItemName(), it.getStation(), it.getKdsStatus(),
                            it.getQty(), it.getNotes(), modsByItem.getOrDefault(it.getId(), List.of())))
                    .toList();
            result.add(new KdsTicketView(
                    order.getId(), order.getDisplayCode(), order.getFulfillmentType(),
                    order.getStatus(), order.getDiningTableId(), order.getNotes(),
                    order.getPaidAt(), itemViews));
        }
        return result;
    }

    /**
     * Advances a single KDS item status and rolls up the parent order status:
     * - all items served -> order completed
     * - all items ready/served -> order ready
     * - any item preparing/ready -> order preparing
     */
    @Transactional
    public KdsStatusUpdateResponse advanceItemStatus(UUID orderItemId, String targetStatus) {
        OrderItem item = orderItemMapper.selectById(orderItemId);
        if (item == null) {
            throw ApiException.notFound("Order item not found: " + orderItemId);
        }
        Order order = orderMapper.selectByIdForUpdate(item.getOrderId());
        if (order == null) {
            throw ApiException.notFound("Parent order not found: " + item.getOrderId());
        }
        if ("pending_payment".equals(order.getStatus()) || "cancelled".equals(order.getStatus())) {
            throw ApiException.conflict(ErrorCode.ORDER_INVALID_STATE,
                    "Cannot update KDS status for order in state: " + order.getStatus());
        }

        Set<String> allowed = ALLOWED_TRANSITIONS.getOrDefault(item.getKdsStatus(), Set.of());
        if (!allowed.contains(targetStatus)) {
            throw ApiException.conflict(ErrorCode.INVALID_KDS_TRANSITION,
                    "Invalid KDS transition from " + item.getKdsStatus() + " to " + targetStatus);
        }

        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        item.setKdsStatus(targetStatus);
        item.setUpdatedAt(now);
        orderItemMapper.updateById(item);

        List<OrderItem> siblings = orderItemMapper.selectList(
                new LambdaQueryWrapper<OrderItem>().eq(OrderItem::getOrderId, order.getId()));

        boolean allServed = siblings.stream().allMatch(s -> "served".equals(s.getKdsStatus()));
        boolean allReadyOrServed = siblings.stream()
                .allMatch(s -> "ready".equals(s.getKdsStatus()) || "served".equals(s.getKdsStatus()));
        boolean anyStarted = siblings.stream()
                .anyMatch(s -> !"queued".equals(s.getKdsStatus()));

        String oldOrderStatus = order.getStatus();
        String newOrderStatus = oldOrderStatus;
        if (allServed) {
            newOrderStatus = "completed";
        } else if (allReadyOrServed) {
            newOrderStatus = "ready";
        } else if (anyStarted && "queued".equals(oldOrderStatus)) {
            newOrderStatus = "preparing";
        }

        boolean orderPromoted = !newOrderStatus.equals(oldOrderStatus);
        if (orderPromoted) {
            order.setStatus(newOrderStatus);
            order.setUpdatedAt(now);
            orderMapper.updateById(order);
        }

        publishEvent(
                order,
                item.getStation(),
                targetStatus,
                orderPromoted ? "ORDER_" + newOrderStatus.toUpperCase(Locale.ROOT) : "ITEM_" + targetStatus.toUpperCase(Locale.ROOT),
                Map.of("orderItemId", item.getId().toString(), "itemName", item.getItemName())
        );

        return new KdsStatusUpdateResponse(item.getId(), targetStatus, order.getId(), order.getStatus(), orderPromoted);
    }

    /**
     * Safe public pickup status projection with ZERO PII and ZERO financial fields.
     */
    public PickupBoardResponse getPickupBoard(UUID outletId, String fulfillmentType) {
        Outlet outlet = outletService.getById(outletId);
        if (!Boolean.TRUE.equals(outlet.getIsActive())) {
            throw ApiException.notFound("Outlet is inactive: " + outletId);
        }
        List<Order> orders = orderMapper.selectList(new LambdaQueryWrapper<Order>()
                .eq(Order::getOutletId, outletId)
                .in(Order::getStatus, List.of("queued", "preparing", "ready"))
                .eq(fulfillmentType != null && !fulfillmentType.isBlank(), Order::getFulfillmentType, fulfillmentType)
                .orderByDesc(Order::getUpdatedAt));

        List<PickupTicketTile> preparing = new ArrayList<>();
        List<PickupTicketTile> ready = new ArrayList<>();
        for (Order o : orders) {
            PickupTicketTile tile = new PickupTicketTile(
                    o.getDisplayCode(),
                    o.getFulfillmentType(),
                    o.getStatus(),
                    o.getUpdatedAt()
            );
            if ("ready".equals(o.getStatus())) {
                ready.add(tile);
            } else {
                preparing.add(tile);
            }
        }

        return new PickupBoardResponse(
                outlet.getId(),
                outlet.getCode(),
                outlet.getName(),
                preparing,
                ready,
                OffsetDateTime.now(ZoneOffset.UTC)
        );
    }

    public record KdsItemView(
            UUID id, String itemName, String station, String kdsStatus,
            Integer qty, String notes, List<String> modifiers
    ) {}

    public record KdsTicketView(
            UUID orderId, String displayCode, String fulfillmentType, String orderStatus,
            UUID diningTableId, String notes, OffsetDateTime paidAt, List<KdsItemView> items
    ) {}

    public record KdsStatusUpdateResponse(
            UUID orderItemId, String itemKdsStatus, UUID orderId, String orderStatus, boolean orderPromoted
    ) {}

    public record PickupTicketTile(
            String displayCode, String fulfillmentType, String orderStatus, OffsetDateTime updatedAt
    ) {}

    public record PickupBoardResponse(
            UUID outletId, String outletCode, String outletName,
            List<PickupTicketTile> preparing, List<PickupTicketTile> ready,
            OffsetDateTime generatedAt
    ) {}
}
