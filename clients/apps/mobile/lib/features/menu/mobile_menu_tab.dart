import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../mobile_providers.dart';
import 'mobile_cart_checkout_sheet.dart';
import 'mobile_modifier_sheet.dart';

class MobileMenuTab extends ConsumerStatefulWidget {
  const MobileMenuTab({
    required this.outlets,
    required this.selectedOutlet,
    super.key,
  });

  final List<OutletDto> outlets;
  final OutletDto selectedOutlet;

  @override
  ConsumerState<MobileMenuTab> createState() => _MobileMenuTabState();
}

class _MobileMenuTabState extends ConsumerState<MobileMenuTab> {
  String? _selectedCategoryId;

  Future<void> _showOutletPicker() async {
    final l10n = RamuLocalizations.of(context);
    final chosen = await showModalBottomSheet<OutletDto>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.outletPickerTitle,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.outletSwitchClearsCart,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final outlet in widget.outlets)
                ListTile(
                  leading: Icon(
                    outlet.id == widget.selectedOutlet.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(outlet.name),
                  subtitle:
                      outlet.address != null ? Text(outlet.address!) : null,
                  onTap: () => Navigator.of(ctx).pop(outlet),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && chosen.id != widget.selectedOutlet.id && mounted) {
      ref.read(mobileSelectedOutletIdProvider.notifier).state = chosen.id;
      ref.read(mobileCartProvider.notifier).clear();
      setState(() => _selectedCategoryId = null);
    }
  }

  Future<void> _onTapItem(MenuItemDto item) async {
    if (!item.canOrder) return;
    if (item.modifiers.isEmpty) {
      ref.read(mobileCartProvider.notifier).addItem(
            menuItem: item,
            qty: 1,
            modifiers: const <ModifierOptionDto>[],
          );
      return;
    }
    final selection = await showModalBottomSheet<MobileModifierSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MobileModifierSheet(
        item: item,
        currencyCode: widget.selectedOutlet.currencyCode,
      ),
    );
    if (selection != null && mounted) {
      ref.read(mobileCartProvider.notifier).addItem(
            menuItem: item,
            qty: selection.qty,
            modifiers: selection.selectedModifiers,
            notes: selection.notes,
          );
    }
  }

  Future<void> _openCheckout() async {
    final placed = await showModalBottomSheet<OrderDetailDto>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MobileCartCheckoutSheet(outlet: widget.selectedOutlet),
    );
    if (placed != null && mounted) {
      await showOrderPlacedDialog(context, placed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final menuAsync = ref.watch(mobileOutletMenuProvider(widget.selectedOutlet.id));
    final cart = ref.watch(mobileCartProvider);
    final tableQr = ref.watch(activeTableQrProvider);
    final currency = widget.selectedOutlet.currencyCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tableQr != null)
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const RamuMascot(
                pose: RamuMascotPose.hostTableQr,
                size: 44,
                borderRadius: 10,
              ),
              title: Text(
                l10n.tableQrActiveBanner(
                  tableQr.table.tableCode,
                  tableQr.outlet.name,
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l10n.tableQrGuestNote),
              trailing: TextButton(
                onPressed: () {
                  ref.read(activeTableQrProvider.notifier).state = null;
                  ref.read(mobileCartProvider.notifier).clear();
                },
                child: Text(l10n.tableQrLeave),
              ),
            ),
          )
        else
          Material(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(widget.selectedOutlet.name),
              subtitle: widget.selectedOutlet.address != null
                  ? Text(
                      widget.selectedOutlet.address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
              trailing: TextButton(
                onPressed: _showOutletPicker,
                child: Text(l10n.chooseOutlet),
              ),
            ),
          ),
        Expanded(
          child: menuAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.errorGeneric(e.toString())),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => ref.invalidate(
                      mobileOutletMenuProvider(widget.selectedOutlet.id),
                    ),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
            data: (menu) {
              final cats = _selectedCategoryId == null
                  ? menu.categories
                  : menu.categories
                      .where((c) => c.id == _selectedCategoryId)
                      .toList();
              final items = cats.expand((c) => c.items).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(l10n.allCategories),
                            selected: _selectedCategoryId == null,
                            onSelected: (_) =>
                                setState(() => _selectedCategoryId = null),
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
                            message: l10n.menuEmpty,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                            itemCount: items.length,
                            itemBuilder: (context, idx) {
                              final item = items[idx];
                              final disabled = !item.canOrder;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                color: disabled
                                    ? Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest
                                    : null,
                                child: ListTile(
                                  enabled: !disabled,
                                  onTap: disabled ? null : () => _onTapItem(item),
                                  leading: disabled
                                      ? const RamuMascot(
                                          pose: RamuMascotPose.kitchenSoldOut,
                                          size: 56,
                                          borderRadius: 10,
                                        )
                                      : RamuStorageImage(
                                          storagePath: item.imageStoragePath,
                                          defaultBucket:
                                              RamuStorageBuckets.menuImages,
                                          width: 56,
                                          height: 56,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          fallbackIcon:
                                              Icons.local_cafe_outlined,
                                          dimmed: disabled,
                                          semanticLabel: item.name,
                                        ),
                                  title: Text(item.name),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (item.description != null &&
                                          item.description!.isNotEmpty)
                                        Text(
                                          item.description!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          if (item.hasPriceOverride)
                                            Text(
                                              CurrencyFormatter.formatMoney(
                                                item.basePrice,
                                                currency,
                                              ),
                                              style: const TextStyle(
                                                decoration:
                                                    TextDecoration.lineThrough,
                                                fontSize: 12,
                                              ),
                                            ),
                                          Text(
                                            CurrencyFormatter.formatMoney(
                                              item.effectivePrice,
                                              currency,
                                            ),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (!disabled &&
                                              item.portionsLeft != null)
                                            Text(
                                              l10n.portionsLeftToday(
                                                item.portionsLeft!,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          if (disabled)
                                            Text(
                                              item.isAvailable
                                                  ? l10n.soldOutToday
                                                  : l10n.soldOut86,
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .error,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: disabled
                                      ? null
                                      : const Icon(Icons.add_circle_outline),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
        if (cart.lines.isNotEmpty)
          Material(
            elevation: 6,
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.cartItemCount(cart.totalItems)} • '
                      '${CurrencyFormatter.formatMoney(cart.estimatedSubtotal, currency)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton(
                    onPressed: _openCheckout,
                    child: Text(l10n.viewCart),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
