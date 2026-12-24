import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/l10n_helpers.dart';
import 'kds_providers.dart';

class KdsBoardView extends ConsumerStatefulWidget {
  const KdsBoardView({required this.outletId, super.key});

  final String outletId;

  @override
  ConsumerState<KdsBoardView> createState() => _KdsBoardViewState();
}

class _KdsBoardViewState extends ConsumerState<KdsBoardView> {
  StreamSubscription<void>? _realtimeSub;
  Timer? _pollTimer;
  String? _busyItemId;

  @override
  void initState() {
    super.initState();
    _setupUpdates(widget.outletId);
  }

  @override
  void didUpdateWidget(covariant KdsBoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.outletId != widget.outletId) {
      _setupUpdates(widget.outletId);
    }
  }

  void _setupUpdates(String outletId) {
    unawaited(_realtimeSub?.cancel());
    _pollTimer?.cancel();

    final realtime = ref.read(kdsRealtimeServiceProvider);
    if (RamuSupabase.isInitialized) {
      realtime.subscribe(outletId);
      _realtimeSub = realtime.updates.listen((_) {
        if (mounted) {
          ref.invalidate(kdsQueueProvider(outletId));
        }
      });
    } else if (ref.read(kdsAutoPollEnabledProvider)) {
      _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        if (mounted) {
          ref.invalidate(kdsQueueProvider(outletId));
        }
      });
    }
  }

  @override
  void dispose() {
    unawaited(_realtimeSub?.cancel());
    _pollTimer?.cancel();
    super.dispose();
  }

  KdsStatus? _nextStatus(KdsStatus current) => switch (current) {
    KdsStatus.queued => KdsStatus.preparing,
    KdsStatus.preparing => KdsStatus.ready,
    KdsStatus.ready => KdsStatus.served,
    KdsStatus.served => null,
  };

  String _nextLabel(RamuLocalizations l10n, KdsStatus current) =>
      switch (current) {
        KdsStatus.queued => l10n.kdsStartPrep,
        KdsStatus.preparing => l10n.kdsMarkReady,
        KdsStatus.ready => l10n.kdsMarkServed,
        KdsStatus.served => l10n.kdsStatusServed,
      };

  Color _statusColor(KdsStatus status) => switch (status) {
    KdsStatus.queued => Colors.blueGrey,
    KdsStatus.preparing => Colors.orange.shade700,
    KdsStatus.ready => Colors.green.shade700,
    KdsStatus.served => Colors.grey,
  };

  Future<void> _advance(KdsTicketDto ticket, KdsItemDto item) async {
    final target = _nextStatus(item.kdsStatus);
    if (target == null || _busyItemId != null) {
      return;
    }
    final l10n = RamuLocalizations.of(context);
    setState(() => _busyItemId = item.id);
    try {
      final update = await ref
          .read(ramuApiClientProvider)
          .advanceKdsItemStatus(item.id, target);
      ref.invalidate(kdsQueueProvider(widget.outletId));
      if (!mounted) return;
      if (update.orderPromoted && update.orderStatus == OrderStatus.ready) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.kdsOrderPromotedReady(ticket.displayCode)),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errorGeneric(e.toString()))));
    } finally {
      if (mounted) {
        setState(() => _busyItemId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final station = ref.watch(kdsStationFilterProvider);
    final queueAsync = ref.watch(kdsQueueProvider(widget.outletId));
    final isLive = RamuSupabase.isInitialized;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ChoiceChip(
                label: Text(l10n.kdsStationAll),
                selected: station == null,
                onSelected: (_) =>
                    ref.read(kdsStationFilterProvider.notifier).state = null,
              ),
              for (final s in PrepStation.values)
                ChoiceChip(
                  label: Text(l10n.stationLabel(s)),
                  selected: station == s,
                  onSelected: (_) =>
                      ref.read(kdsStationFilterProvider.notifier).state = s,
                ),
              Chip(
                avatar: Icon(
                  Icons.circle,
                  size: 10,
                  color: isLive ? Colors.green : Colors.amber.shade700,
                ),
                label: Text(
                  isLive ? l10n.kdsRealtimeLive : l10n.kdsPollingMode,
                ),
              ),
              IconButton(
                tooltip: l10n.refresh,
                onPressed: () =>
                    ref.invalidate(kdsQueueProvider(widget.outletId)),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Expanded(
          child: queueAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (tickets) {
              if (tickets.isEmpty) {
                return RamuMascotEmptyState(
                  pose: RamuMascotPose.kdsIdleCaughtUp,
                  message: l10n.kdsQueueEmpty,
                  mascotSize: 112,
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 420,
                  mainAxisExtent: 340,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  final elapsed = ticket.paidAt != null
                      ? DateTime.now().difference(ticket.paidAt!).inMinutes
                      : 0;
                  final statusColor = switch (ticket.orderStatus) {
                    OrderStatus.ready => Colors.green.shade700,
                    OrderStatus.preparing => Colors.orange.shade800,
                    _ => Theme.of(context).colorScheme.onSurfaceVariant,
                  };
                  return Card(
                    margin: EdgeInsets.zero,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: statusColor, width: 5),
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              if (ticket.orderStatus == OrderStatus.ready) ...[
                                const RamuMascot(
                                  pose: RamuMascotPose.kdsReady,
                                  size: 34,
                                  borderRadius: 8,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Text(
                                  ticket.displayCode,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  l10n.fulfillmentLabel(ticket.fulfillmentType),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${l10n.orderStatusLabel(ticket.orderStatus)} • '
                            '${l10n.kdsElapsedMinutes(elapsed < 0 ? 0 : elapsed)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Divider(height: 12),
                          Expanded(
                            child: ListView.separated(
                              itemCount: ticket.items.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 8),
                              itemBuilder: (context, itemIdx) {
                                final item = ticket.items[itemIdx];
                                final next = _nextStatus(item.kdsStatus);
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${item.qty}x ${item.itemName}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          l10n.stationLabel(item.station),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                    if (item.modifiers.isNotEmpty)
                                      Text(
                                        item.modifiers.join(', '),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    if (item.notes != null &&
                                        item.notes!.isNotEmpty)
                                      Text(
                                        item.notes!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontStyle: FontStyle.italic,
                                            ),
                                      ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _statusColor(
                                              item.kdsStatus,
                                            ).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.kdsStatusLabel(item.kdsStatus),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: _statusColor(
                                                item.kdsStatus,
                                              ),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (next != null)
                                          FilledButton(
                                            onPressed: _busyItemId == item.id
                                                ? null
                                                : () => _advance(ticket, item),
                                            child: Text(
                                              _nextLabel(l10n, item.kdsStatus),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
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
