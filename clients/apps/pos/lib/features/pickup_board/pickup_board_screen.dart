import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/l10n_helpers.dart';
import '../../shared/language_toggle_button.dart';
import '../pos/pos_providers.dart';

final pickupBoardAutoPollEnabledProvider = Provider<bool>((ref) => true);

final pickupBoardProvider = FutureProvider.family<
    PickupBoardDto,
    ({String outletId, FulfillmentType? fulfillment})>((ref, key) async {
  return ref.watch(ramuApiClientProvider).fetchPickupBoard(
        key.outletId,
        fulfillmentType: key.fulfillment,
      );
});

class PickupBoardScreen extends ConsumerStatefulWidget {
  const PickupBoardScreen({this.initialOutletId, super.key});

  final String? initialOutletId;

  @override
  ConsumerState<PickupBoardScreen> createState() => _PickupBoardScreenState();
}

class _PickupBoardScreenState extends ConsumerState<PickupBoardScreen> {
  String? _selectedOutletId;
  FulfillmentType? _fulfillmentFilter;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _selectedOutletId = widget.initialOutletId;
    if (ref.read(pickupBoardAutoPollEnabledProvider)) {
      _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        if (mounted && _selectedOutletId != null) {
          ref.invalidate(
            pickupBoardProvider(
              (outletId: _selectedOutletId!, fulfillment: _fulfillmentFilter),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Widget _buildColumn({
    required String title,
    required List<PickupTicketTileDto> tickets,
    required Color accentColor,
    required String emptyText,
    required bool isReady,
  }) {
    final l10n = RamuLocalizations.of(context);
    return Card(
      color: accentColor.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                RamuMascot(
                  pose: isReady
                      ? RamuMascotPose.kdsReady
                      : RamuMascotPose.kitchenPreparing,
                  size: 42,
                  borderRadius: 10,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Chip(label: Text('${tickets.length}')),
              ],
            ),
            const Divider(height: 24),
            if (tickets.isEmpty)
              Expanded(
                child: RamuMascotEmptyState(
                  pose: isReady
                      ? RamuMascotPose.kdsReady
                      : RamuMascotPose.kdsIdleCaughtUp,
                  message: emptyText,
                  mascotSize: 96,
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final ticket in tickets)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isReady ? 24 : 18,
                            vertical: isReady ? 18 : 14,
                          ),
                          decoration: BoxDecoration(
                            color: isReady
                                ? accentColor
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor,
                              width: isReady ? 0 : 2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                ticket.displayCode,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isReady
                                          ? Colors.white
                                          : Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.fulfillmentLabel(ticket.fulfillmentType),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: isReady
                                          ? Colors.white70
                                          : Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final outletsAsync = ref.watch(outletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickupBoardTitle),
        actions: const [LanguageToggleButton()],
      ),
      body: outletsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (outlets) {
          if (outlets.isEmpty) {
            return Center(child: Text(l10n.noOutletsAvailable));
          }
          final outletId = _selectedOutletId ?? outlets.first.id;
          _selectedOutletId = outletId;
          final key = (outletId: outletId, fulfillment: _fulfillmentFilter);
          final boardAsync = ref.watch(pickupBoardProvider(key));

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: outletId,
                        decoration: InputDecoration(
                          labelText: l10n.selectOutlet,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          for (final o in outlets)
                            DropdownMenuItem(
                              value: o.id,
                              child: Text(
                                o.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedOutletId = val);
                          }
                        },
                      ),
                    ),
                    ChoiceChip(
                      label: Text(l10n.filterAll),
                      selected: _fulfillmentFilter == null,
                      onSelected: (_) =>
                          setState(() => _fulfillmentFilter = null),
                    ),
                    ChoiceChip(
                      label: Text(l10n.pickup),
                      selected: _fulfillmentFilter == FulfillmentType.pickup,
                      onSelected: (_) => setState(
                        () => _fulfillmentFilter = FulfillmentType.pickup,
                      ),
                    ),
                    ChoiceChip(
                      label: Text(l10n.dineIn),
                      selected: _fulfillmentFilter == FulfillmentType.dineIn,
                      onSelected: (_) => setState(
                        () => _fulfillmentFilter = FulfillmentType.dineIn,
                      ),
                    ),
                    Chip(
                      avatar: Icon(
                        Icons.circle,
                        size: 10,
                        color: Colors.amber.shade700,
                      ),
                      label: Text(l10n.kdsPollingMode),
                    ),
                    IconButton(
                      tooltip: l10n.refresh,
                      onPressed: () => ref.invalidate(pickupBoardProvider(key)),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: boardAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text(l10n.errorGeneric(e.toString()))),
                    data: (board) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final prepCol = _buildColumn(
                                title: l10n.pickupPreparingColumn,
                                tickets: board.preparing,
                                accentColor: Colors.orange.shade800,
                                emptyText: l10n.pickupEmptyPreparing,
                                isReady: false,
                              );
                              final readyCol = _buildColumn(
                                title: l10n.pickupReadyColumn,
                                tickets: board.ready,
                                accentColor: Colors.green.shade700,
                                emptyText: l10n.pickupEmptyReady,
                                isReady: true,
                              );
                              if (constraints.maxWidth >= 700) {
                                return Row(
                                  children: [
                                    Expanded(child: prepCol),
                                    const SizedBox(width: 16),
                                    Expanded(child: readyCol),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  Expanded(child: readyCol),
                                  const SizedBox(height: 12),
                                  Expanded(child: prepCol),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            l10n.pickupReadyBannerNote,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
