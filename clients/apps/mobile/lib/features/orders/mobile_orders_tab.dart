import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_l10n_helpers.dart';
import '../auth/customer_auth_sheet.dart';
import '../mobile_providers.dart';

class MobileOrdersTab extends ConsumerStatefulWidget {
  const MobileOrdersTab({super.key});

  @override
  ConsumerState<MobileOrdersTab> createState() => _MobileOrdersTabState();
}

class _MobileOrdersTabState extends ConsumerState<MobileOrdersTab> {
  StreamSubscription<void>? _realtimeSub;
  String? _subscribedAuthId;

  void _ensureSubscription(String? authUserId) {
    if (authUserId == _subscribedAuthId) return;
    unawaited(_realtimeSub?.cancel());
    _realtimeSub = null;
    _subscribedAuthId = authUserId;
    if (authUserId == null || !RamuSupabase.isInitialized) return;

    final service = ref.read(customerOrderRealtimeProvider);
    service.subscribe(authUserId);
    _realtimeSub = service.updates.listen((_) {
      if (mounted) {
        ref.invalidate(customerOrdersProvider);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_realtimeSub?.cancel());
    super.dispose();
  }

  Future<void> _showOrderDetail(OrderDto order) async {
    final l10n = RamuLocalizations.of(context);
    try {
      final detail =
          await ref.read(ramuApiClientProvider).getCustomerOrder(order.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.orderDetailTitle(detail.order.displayCode)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.orderStatusLabel(detail.order.status)} • '
                  '${l10n.fulfillmentLabel(detail.order.fulfillmentType)}',
                ),
                const Divider(),
                Text(
                  l10n.orderItemsTitle,
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                for (final line in detail.items) ...[
                  Text('${line.item.qty}x ${line.item.itemName}'),
                  if (line.modifiers.isNotEmpty)
                    Text(
                      line.modifiers.map((m) => m.modifierName).join(', '),
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                ],
                const Divider(),
                Text(
                  '${l10n.totalDueLabel}: ${CurrencyFormatter.formatMoney(detail.order.totalAmount, detail.order.currencyCode)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final isCustomer = auth.isAuthenticated && auth.profile!.isCustomer;
    _ensureSubscription(isCustomer ? auth.profile!.authUserId : null);

    if (!isCustomer) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.signInRequiredTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.signInForOrdersPrompt),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => showCustomerAuthSheet(context),
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ordersAsync = ref.watch(customerOrdersProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(
            children: [
              Text(
                l10n.myOrdersTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              if (RamuSupabase.isInitialized)
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.circle, size: 8, color: Colors.green),
                  label: Text(l10n.orderLiveBadge),
                ),
              const Spacer(),
              IconButton(
                tooltip: l10n.refresh,
                onPressed: () => ref.invalidate(customerOrdersProvider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Expanded(
          child: ordersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (orders) {
              if (orders.isEmpty) {
                return RamuMascotEmptyState(
                  pose: RamuMascotPose.baristaWelcome,
                  message: l10n.myOrdersEmpty,
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(customerOrdersProvider);
                  await ref.read(customerOrdersProvider.future);
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, idx) {
                    final order = orders[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        onTap: () => _showOrderDetail(order),
                        title: Text(
                          '${order.displayCode} — ${l10n.fulfillmentLabel(order.fulfillmentType)}',
                        ),
                        subtitle: Text(
                          '${l10n.orderStatusLabel(order.status)} • '
                          '${formatDateTime(order.createdAt)}',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatMoney(
                                order.totalAmount,
                                order.currencyCode,
                              ),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            if (order.pointsEarned > 0)
                              Text(
                                l10n.pointsEarnedTag(order.pointsEarned),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green.shade700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
