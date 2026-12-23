package com.ramu.modules.orders.service;

import com.ramu.modules.orders.mapper.OrderMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;

/** Cancels unpaid orders that still hold capped portions, so abandoned carts do not sell out a special. */
@Slf4j
@Component
@RequiredArgsConstructor
public class OrderExpiryJob {

    private final OrderMapper orderMapper;
    private final OrderService orderService;

    @Value("${ramu.orders.unpaid-hold-minutes:15}")
    private long holdMinutes;

    @Scheduled(fixedDelayString = "${ramu.orders.expiry-check-ms:60000}")
    public void expireUnpaidOrders() {
        OffsetDateTime cutoff = OffsetDateTime.now(ZoneOffset.UTC).minusMinutes(holdMinutes);
        for (UUID orderId : orderMapper.selectStaleHoldingOrderIds(cutoff)) {
            try {
                orderService.expireUnpaidOrder(orderId, cutoff);
            } catch (Exception e) {
                log.warn("Could not expire unpaid order {}", orderId, e);
            }
        }
    }
}
