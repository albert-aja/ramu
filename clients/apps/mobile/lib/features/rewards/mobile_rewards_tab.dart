import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_l10n_helpers.dart';
import '../auth/customer_auth_sheet.dart';
import '../mobile_providers.dart';

enum _RewardsSection { catalog, coupons, history }

class MobileRewardsTab extends ConsumerStatefulWidget {
  const MobileRewardsTab({super.key});

  @override
  ConsumerState<MobileRewardsTab> createState() => _MobileRewardsTabState();
}

class _MobileRewardsTabState extends ConsumerState<MobileRewardsTab> {
  _RewardsSection _section = _RewardsSection.catalog;
  String? _redeemingId;

  Future<void> _redeem(RewardDto reward) async {
    final l10n = RamuLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.redeemConfirmTitle),
        content: Text(l10n.redeemConfirmBody(reward.pointsCost, reward.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _redeemingId = reward.id);
    try {
      final coupon =
          await ref.read(ramuApiClientProvider).redeemReward(reward.id);
      ref.invalidate(customerLoyaltyProvider);
      ref.invalidate(mobilePublicRewardsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.redeemSuccessToast(coupon.code))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _redeemingId = null);
      }
    }
  }

  Widget _buildCatalog(List<RewardDto> rewards, int? balance) {
    final l10n = RamuLocalizations.of(context);
    if (rewards.isEmpty) {
      return RamuMascotEmptyState(
        pose: RamuMascotPose.rewardsKeepBrewing,
        message: l10n.rewardsEmpty,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: rewards.length,
      itemBuilder: (context, idx) {
        final reward = rewards[idx];
        final canAfford = balance != null && balance >= reward.pointsCost;
        final canRedeem =
            balance != null && canAfford && !reward.isOutOfStock;
        final fallbackIcon = switch (reward.rewardType) {
          'merch' => Icons.shopping_bag_outlined,
          'free_item' => Icons.local_cafe_outlined,
          _ => Icons.confirmation_number_outlined,
        };
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                RamuStorageImage(
                  storagePath: reward.imageStoragePath,
                  defaultBucket: RamuStorageBuckets.merchImages,
                  width: 56,
                  height: 56,
                  borderRadius: BorderRadius.circular(10),
                  fallbackIcon: fallbackIcon,
                  dimmed: reward.isOutOfStock,
                  semanticLabel: reward.name,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (reward.description != null &&
                          reward.description!.isNotEmpty)
                        Text(reward.description!),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          Text(
                            l10n.pointsUnit(reward.pointsCost),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (reward.stockRemaining != null)
                            Text(
                              reward.isOutOfStock
                                  ? l10n.outOfStock
                                  : l10n.stockLeftLabel(reward.stockRemaining!),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (balance != null)
                  FilledButton(
                    onPressed: canRedeem && _redeemingId == null
                        ? () => _redeem(reward)
                        : null,
                    child: Text(
                      reward.isOutOfStock
                          ? l10n.outOfStock
                          : (!canAfford
                              ? l10n.insufficientPoints
                              : l10n.redeemAction),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCoupons(List<CustomerCouponDto> coupons) {
    final l10n = RamuLocalizations.of(context);
    if (coupons.isEmpty) {
      return RamuMascotEmptyState(
        pose: RamuMascotPose.rewardsCelebrate,
        message: l10n.noCouponsYet,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: coupons.length,
      itemBuilder: (context, idx) {
        final coupon = coupons[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              coupon.code,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${l10n.couponStatusLabel(coupon.status)} • '
              '${l10n.couponExpiresOn(formatShortDate(coupon.expiresAt))}',
            ),
            trailing: coupon.isAvailable
                ? FilledButton.tonal(
                    onPressed: () {
                      ref
                          .read(mobileCartProvider.notifier)
                          .setCouponCode(coupon.code);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.couponAppliedToast(coupon.code)),
                        ),
                      );
                    },
                    child: Text(l10n.applyCouponToCart),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildHistory(List<LoyaltyLedgerEntryDto> entries) {
    final l10n = RamuLocalizations.of(context);
    if (entries.isEmpty) {
      return RamuMascotEmptyState(
        pose: RamuMascotPose.rewardsKeepBrewing,
        message: l10n.noPointsHistoryYet,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      itemBuilder: (context, idx) {
        final entry = entries[idx];
        final isEarn = entry.pointsDelta >= 0;
        final deltaStr =
            isEarn ? '+${entry.pointsDelta}' : '${entry.pointsDelta}';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(l10n.ledgerEntryLabel(entry.entryType)),
            subtitle: Text(
              '${entry.reason ?? ''} • ${formatDateTime(entry.createdAt)}',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  deltaStr,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isEarn ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
                Text(
                  l10n.pointsUnit(entry.balanceAfter),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final rewardsAsync = ref.watch(mobilePublicRewardsProvider);
    final isCustomer = auth.isAuthenticated && auth.profile!.isCustomer;

    if (!isCustomer) {
      return Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.signInRequiredTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.signInForRewardsPrompt),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => showCustomerAuthSheet(context),
                    child: Text(l10n.signIn),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: rewardsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.errorGeneric(e.toString()))),
              data: (rewards) => _buildCatalog(rewards, null),
            ),
          ),
        ],
      );
    }

    final loyaltyAsync = ref.watch(customerLoyaltyProvider);
    return loyaltyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
      data: (loyalty) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const RamuMascot(
                    pose: RamuMascotPose.rewardsCelebrate,
                    size: 52,
                    borderRadius: 12,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.loyaltyBalanceLabel,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Text(
                        l10n.pointsUnit(loyalty.pointsBalance),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: l10n.refresh,
                    onPressed: () {
                      ref.invalidate(customerLoyaltyProvider);
                      ref.invalidate(mobilePublicRewardsProvider);
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SegmentedButton<_RewardsSection>(
              segments: [
                ButtonSegment(
                  value: _RewardsSection.catalog,
                  label: Text(l10n.rewardsCatalogTab),
                ),
                ButtonSegment(
                  value: _RewardsSection.coupons,
                  label: Text(l10n.myCouponsTab),
                ),
                ButtonSegment(
                  value: _RewardsSection.history,
                  label: Text(l10n.pointsHistoryTab),
                ),
              ],
              selected: <_RewardsSection>{_section},
              onSelectionChanged: (sel) =>
                  setState(() => _section = sel.first),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: switch (_section) {
              _RewardsSection.catalog => rewardsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) =>
                      Center(child: Text(l10n.errorGeneric(e.toString()))),
                  data: (rewards) =>
                      _buildCatalog(rewards, loyalty.pointsBalance),
                ),
              _RewardsSection.coupons => _buildCoupons(loyalty.coupons),
              _RewardsSection.history => _buildHistory(loyalty.ledgerItems),
            },
          ),
        ],
      ),
    );
  }
}
