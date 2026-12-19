package com.ramu;

import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.Reward;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.loyalty.mapper.RewardMapper;
import com.ramu.modules.loyalty.service.LoyaltyService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.*;

class ConcurrentRewardRedemptionIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired private CustomerMapper customerMapper;
    @Autowired private RewardMapper rewardMapper;
    @Autowired private LoyaltyService loyaltyService;

    @Test
    void concurrentRedemptionsNeverDrivePointsOrStockNegative() throws Exception {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        String suffix = UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        // Scenario A: 1 customer has points for strictly 1 redemption; 8 threads race
        Customer customer = new Customer();
        customer.setId(UUID.randomUUID());
        customer.setAuthUserId(UUID.randomUUID());
        customer.setFullName("Racer " + suffix);
        customer.setPointsBalance(50L);
        customer.setVersion(0);
        customer.setCreatedAt(now);
        customer.setUpdatedAt(now);
        customerMapper.insert(customer);

        Reward unlimitedReward = new Reward();
        unlimitedReward.setId(UUID.randomUUID());
        unlimitedReward.setCode("RACE-PTS-" + suffix);
        unlimitedReward.setName("Points Race Reward");
        unlimitedReward.setRewardType("discount_coupon");
        unlimitedReward.setPointsCost(50L);
        unlimitedReward.setValidDays(30);
        unlimitedReward.setIsActive(true);
        unlimitedReward.setVersion(0);
        unlimitedReward.setCreatedAt(now);
        unlimitedReward.setUpdatedAt(now);
        rewardMapper.insert(unlimitedReward);

        int threads = 8;
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch start = new CountDownLatch(1);
        AtomicInteger successes = new AtomicInteger();
        AtomicInteger failures = new AtomicInteger();

        for (int i = 0; i < threads; i++) {
            pool.submit(() -> {
                ready.countDown();
                try {
                    start.await();
                    loyaltyService.redeemReward(customer.getId(), unlimitedReward.getId());
                    successes.incrementAndGet();
                } catch (Exception e) {
                    failures.incrementAndGet();
                }
            });
        }
        ready.await();
        start.countDown();
        pool.shutdown();
        assertThat(pool.awaitTermination(20, TimeUnit.SECONDS)).isTrue();

        assertThat(successes.get()).isEqualTo(1);
        assertThat(failures.get()).isEqualTo(threads - 1);
        assertThat(customerMapper.selectById(customer.getId()).getPointsBalance()).isEqualTo(0L);

        // Scenario B: 1 stock left, 6 wealthy customers race
        Reward scarce = new Reward();
        scarce.setId(UUID.randomUUID());
        scarce.setCode("RACE-STK-" + suffix);
        scarce.setName("Limited Tote");
        scarce.setRewardType("merch");
        scarce.setPointsCost(20L);
        scarce.setStockLimit(1);
        scarce.setStockRemaining(1);
        scarce.setValidDays(30);
        scarce.setIsActive(true);
        scarce.setVersion(0);
        scarce.setCreatedAt(now);
        scarce.setUpdatedAt(now);
        rewardMapper.insert(scarce);

        List<UUID> customerIds = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            Customer c = new Customer();
            c.setId(UUID.randomUUID());
            c.setAuthUserId(UUID.randomUUID());
            c.setFullName("Buyer " + i);
            c.setPointsBalance(100L);
            c.setVersion(0);
            c.setCreatedAt(now);
            c.setUpdatedAt(now);
            customerMapper.insert(c);
            customerIds.add(c.getId());
        }

        ExecutorService pool2 = Executors.newFixedThreadPool(6);
        CountDownLatch ready2 = new CountDownLatch(6);
        CountDownLatch start2 = new CountDownLatch(1);
        AtomicInteger stockWins = new AtomicInteger();

        for (UUID cid : customerIds) {
            pool2.submit(() -> {
                ready2.countDown();
                try {
                    start2.await();
                    loyaltyService.redeemReward(cid, scarce.getId());
                    stockWins.incrementAndGet();
                } catch (Exception ignored) {
                }
            });
        }
        ready2.await();
        start2.countDown();
        pool2.shutdown();
        assertThat(pool2.awaitTermination(20, TimeUnit.SECONDS)).isTrue();

        assertThat(stockWins.get()).isEqualTo(1);
        assertThat(rewardMapper.selectById(scarce.getId()).getStockRemaining()).isEqualTo(0);
    }
}
