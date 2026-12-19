import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/l10n_helpers.dart';
import 'dialogs/manager_pin_dialog.dart';
import 'dialogs/split_payment_dialog.dart';
import 'pos_providers.dart';

class OpenOrdersView extends ConsumerWidget {
  const OpenOrdersView({
    required this.outletId,
    required this.currencyCode,
    super.key,
  });

  final String outletId;
  final String currencyCode;

  Future<void> _payOrder(
    BuildContext context,
    WidgetRef ref,
    OrderDto order,
  ) async {
    final result = await showDialog<PaymentCaptureResultDto>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SplitPaymentDialog(order: order, outletId: outletId),
    );
    if (result != null && context.mounted) {
      ref.invalidate(posOrdersProvider(outletId));
      await showPaymentSuccessDialog(context, result, currencyCode);
    }
  }

  Future<void> _voidOrder(
    BuildContext context,
    WidgetRef ref,
    OrderDto order,
  ) async {
    final l10n = RamuLocalizations.of(context);
    final input = await showDialog<ManagerPinInput>(
      context: context,
      builder: (_) => const ManagerPinDialog(),
    );
    if (input == null || !context.mounted) return;
    try {
      await ref.read(ramuApiClientProvider).voidPosOrder(
            order.id,
            managerPin: input.pin,
            reason: input.reason,
          );
      ref.invalidate(posOrdersProvider(outletId));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.voidSuccess(order.displayCode))),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final filter = ref.watch(openOrdersFilterProvider);
    final ordersAsync = ref.watch(posOrdersProvider(outletId));

    const filters = <OrderStatus?>[
      null,
      OrderStatus.pendingPayment,
      OrderStatus.queued,
      OrderStatus.preparing,
      OrderStatus.ready,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              for (final status in filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      status == null
                          ? l10n.filterAll
                          : l10n.orderStatusLabel(status),
                    ),
                    selected: filter == status,
                    onSelected: (_) =>
                        ref.read(openOrdersFilterProvider.notifier).state =
                            status,
                  ),
                ),
              IconButton(
                tooltip: l10n.refresh,
                onPressed: () => ref.invalidate(posOrdersProvider(outletId)),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Expanded(
          child: ordersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (orders) {
              if (orders.isEmpty) {
                return Center(child: Text(l10n.openOrdersEmpty));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(
                        '${order.displayCode} — ${l10n.fulfillmentLabel(order.fulfillmentType)}',
                      ),
                      subtitle: Text(
                        '${l10n.orderStatusLabel(order.status)} • '
                        '${CurrencyFormatter.formatMoney(order.totalAmount, order.currencyCode)}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          if (order.status == OrderStatus.pendingPayment)
                            FilledButton(
                              onPressed: () => _payOrder(context, ref, order),
                              child: Text(l10n.payNow),
                            ),
                          if (order.status != OrderStatus.cancelled)
                            OutlinedButton(
                              onPressed: () => _voidOrder(context, ref, order),
                              child: Text(l10n.voidOrder),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
