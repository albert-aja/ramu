import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import 'dialogs/modifier_picker_dialog.dart';
import 'dialogs/split_payment_dialog.dart';
import 'pos_providers.dart';

class PosRegisterView extends ConsumerStatefulWidget {
  const PosRegisterView({
    required this.outletId,
    required this.currencyCode,
    super.key,
  });

  final String outletId;
  final String currencyCode;

  @override
  ConsumerState<PosRegisterView> createState() => _PosRegisterViewState();
}

class _PosRegisterViewState extends ConsumerState<PosRegisterView> {
  String? _selectedCategoryId;
  String _query = '';
  bool _submitting = false;
  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _onTapItem(MenuItemDto item) async {
    if (!item.canOrder) {
      return;
    }
    if (item.modifiers.isEmpty) {
      ref
          .read(cartProvider.notifier)
          .addItem(
            menuItem: item,
            qty: 1,
            modifiers: const <ModifierOptionDto>[],
          );
      return;
    }
    final result = await showDialog<ModifierSelectionResult>(
      context: context,
      builder: (_) =>
          ModifierPickerDialog(item: item, currencyCode: widget.currencyCode),
    );
    if (result != null && mounted) {
      ref
          .read(cartProvider.notifier)
          .addItem(
            menuItem: item,
            qty: result.qty,
            modifiers: result.selectedModifiers,
            notes: result.notes,
          );
    }
  }

  Future<void> _submitOrder({required bool payNow}) async {
    final l10n = RamuLocalizations.of(context);
    final cart = ref.read(cartProvider);
    if (cart.lines.isEmpty || _submitting) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final payload = CreateOrderPayload(
        outletId: widget.outletId,
        channel: OrderChannel.pos,
        fulfillmentType: cart.fulfillmentType,
        diningTableId: cart.fulfillmentType == FulfillmentType.dineIn
            ? cart.diningTableId
            : null,
        couponCode: _couponController.text.trim(),
        notes: _notesController.text.trim(),
        items: cart.lines
            .map(
              (line) => OrderLinePayload(
                menuItemId: line.menuItem.id,
                qty: line.qty,
                modifierOptionIds: line.modifiers.map((m) => m.id).toList(),
                notes: line.notes,
              ),
            )
            .toList(),
      );

      final detail = await ref
          .read(ramuApiClientProvider)
          .createPosOrder(payload, idempotencyKey: IdempotencyKey.generate());

      ref.read(cartProvider.notifier).clear();
      _couponController.clear();
      _notesController.clear();
      ref.invalidate(posOrdersProvider(widget.outletId));
      ref.invalidate(outletMenuProvider(widget.outletId));

      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.orderCreatedToast(detail.order.displayCode)),
        ),
      );

      if (payNow) {
        final paymentResult = await showDialog<PaymentCaptureResultDto>(
          context: context,
          barrierDismissible: false,
          builder: (_) => SplitPaymentDialog(
            order: detail.order,
            outletId: widget.outletId,
          ),
        );
        if (paymentResult != null && mounted) {
          ref.invalidate(posOrdersProvider(widget.outletId));
          await showPaymentSuccessDialog(
            context,
            paymentResult,
            widget.currencyCode,
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final soldOut = e is RamuApiException && e.code == 'DAILY_LIMIT_REACHED';
      if (soldOut) ref.invalidate(outletMenuProvider(widget.outletId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            soldOut
                ? l10n.dailyLimitReachedError
                : l10n.errorGeneric(e.toString()),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildMenuPane(OutletMenuDto menu) {
    final l10n = RamuLocalizations.of(context);
    final filteredCategories = _selectedCategoryId == null
        ? menu.categories
        : menu.categories.where((c) => c.id == _selectedCategoryId).toList();
    final query = _query.trim().toLowerCase();
    final items = filteredCategories
        .expand((c) => c.items)
        .where((i) => query.isEmpty || i.name.toLowerCase().contains(query))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextFormField(
            initialValue: _query,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: l10n.menuSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(l10n.allCategories),
                  selected: _selectedCategoryId == null,
                  onSelected: (_) => setState(() => _selectedCategoryId = null),
                ),
              ),
              for (final cat in menu.categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat.name),
                    selected: _selectedCategoryId == cat.id,
                    onSelected: (_) =>
                        setState(() => _selectedCategoryId = cat.id),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? RamuMascotEmptyState(
                  pose: RamuMascotPose.baristaWelcome,
                  message: query.isEmpty ? l10n.menuEmpty : l10n.menuNoMatch,
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    mainAxisExtent: 220,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _MenuItemCard(
                      item: item,
                      currencyCode: widget.currencyCode,
                      onTap: () => _onTapItem(item),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCartPane(List<DiningTableDto> tables) {
    final l10n = RamuLocalizations.of(context);
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.cartTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (cart.lines.isNotEmpty)
                  TextButton(
                    onPressed: cartNotifier.clear,
                    child: Text(l10n.clearCart),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<FulfillmentType>(
              segments: [
                ButtonSegment(
                  value: FulfillmentType.dineIn,
                  label: Text(l10n.dineIn),
                ),
                ButtonSegment(
                  value: FulfillmentType.pickup,
                  label: Text(l10n.pickup),
                ),
              ],
              selected: <FulfillmentType>{cart.fulfillmentType},
              onSelectionChanged: (sel) =>
                  cartNotifier.setFulfillmentType(sel.first),
            ),
            if (cart.fulfillmentType == FulfillmentType.dineIn) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: cart.diningTableId,
                decoration: InputDecoration(
                  labelText: l10n.selectTable,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.noTableSelected),
                  ),
                  for (final t in tables)
                    DropdownMenuItem<String?>(
                      value: t.id,
                      child: Text(
                        l10n.tableOptionLabel(t.tableCode, t.capacity),
                      ),
                    ),
                ],
                onChanged: cartNotifier.setDiningTable,
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: cart.lines.isEmpty
                  ? RamuMascotEmptyState(
                      pose: RamuMascotPose.cartEmpty,
                      message: l10n.cartEmpty,
                      mascotSize: 84,
                    )
                  : ListView.separated(
                      itemCount: cart.lines.length,
                      separatorBuilder: (_, __) => const Divider(height: 8),
                      itemBuilder: (context, idx) {
                        final line = cart.lines[idx];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(line.menuItem.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (line.modifiers.isNotEmpty)
                                Text(
                                  line.modifiers.map((m) => m.name).join(', '),
                                ),
                              if (line.notes != null && line.notes!.isNotEmpty)
                                Text(line.notes!),
                              Text(
                                CurrencyFormatter.formatMoney(
                                  line.estimatedLineTotal,
                                  widget.currencyCode,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => cartNotifier.decrementQty(idx),
                              ),
                              Text('${line.qty}'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => cartNotifier.incrementQty(idx),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const Divider(),
            TextField(
              controller: _couponController,
              decoration: InputDecoration(
                labelText: l10n.couponCodeLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.orderNotesLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.estimatedSubtotal,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  CurrencyFormatter.formatMoney(
                    cart.estimatedSubtotal,
                    widget.currencyCode,
                  ),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.serverPricingNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: cart.lines.isEmpty || _submitting
                        ? null
                        : () => _submitOrder(payNow: false),
                    child: Text(l10n.submitOrder),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: cart.lines.isEmpty || _submitting
                        ? null
                        : () => _submitOrder(payNow: true),
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.submitAndPay),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final menuAsync = ref.watch(outletMenuProvider(widget.outletId));
    final tables =
        ref.watch(outletTablesProvider(widget.outletId)).valueOrNull ??
        const <DiningTableDto>[];
    final cart = ref.watch(cartProvider);

    return menuAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.errorGeneric(e.toString())),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () =>
                  ref.invalidate(outletMenuProvider(widget.outletId)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
      data: (menu) => LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 900) {
            return Row(
              children: [
                Expanded(flex: 13, child: _buildMenuPane(menu)),
                Expanded(flex: 7, child: _buildCartPane(tables)),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: _buildMenuPane(menu)),
              Material(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.cartItemCount(cart.totalItems)} — '
                          '${CurrencyFormatter.formatMoney(cart.estimatedSubtotal, widget.currencyCode)}',
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => FractionallySizedBox(
                              heightFactor: 0.85,
                              child: _buildCartPane(tables),
                            ),
                          );
                        },
                        child: Text(l10n.cartTitle),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({
    required this.item,
    required this.currencyCode,
    required this.onTap,
  });

  final MenuItemDto item;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final disabled = !item.canOrder;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: disabled ? theme.colorScheme.surfaceContainerHighest : null,
      child: InkWell(
        onTap: disabled ? null : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 96,
              child: disabled
                  ? const Center(
                      child: RamuMascot(
                        pose: RamuMascotPose.kitchenSoldOut,
                        size: 72,
                        borderRadius: 14,
                      ),
                    )
                  : RamuStorageImage(
                      storagePath: item.imageStoragePath,
                      defaultBucket: RamuStorageBuckets.menuImages,
                      width: double.infinity,
                      height: 96,
                      borderRadius: BorderRadius.zero,
                      fallbackIcon: Icons.restaurant_menu,
                      fallbackIconSize: 32,
                      semanticLabel: item.name,
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.name,
                      maxLines: item.portionsLeft != null ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: disabled ? theme.disabledColor : null,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.hasPriceOverride)
                                Text(
                                  CurrencyFormatter.formatMoney(
                                    item.basePrice,
                                    currencyCode,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                CurrencyFormatter.formatMoney(
                                  item.effectivePrice,
                                  currencyCode,
                                ),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: disabled ? theme.disabledColor : null,
                                ),
                              ),
                              if (!disabled && item.portionsLeft != null)
                                Text(
                                  l10n.portionsLeftToday(item.portionsLeft!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall,
                                ),
                              if (disabled)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    item.isAvailable
                                        ? l10n.soldOutToday
                                        : l10n.soldOut86,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.error,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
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
}
