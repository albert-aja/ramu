import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../mobile_providers.dart';
import 'menu_home_widgets.dart';
import 'mobile_cart_checkout_sheet.dart';
import 'mobile_modifier_sheet.dart';

class MobileMenuTab extends ConsumerStatefulWidget {
  const MobileMenuTab({
    required this.outlets,
    required this.selectedOutlet,
    required this.onOpenPromos,
    required this.onOpenRewards,
    super.key,
  });

  final List<OutletDto> outlets;
  final OutletDto selectedOutlet;
  final VoidCallback onOpenPromos;
  final VoidCallback onOpenRewards;

  @override
  ConsumerState<MobileMenuTab> createState() => _MobileMenuTabState();
}

class _MobileMenuTabState extends ConsumerState<MobileMenuTab> {
  String? _selectedCategoryId;
  String _query = '';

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
                  subtitle: outlet.address != null
                      ? Text(outlet.address!)
                      : null,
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
      ref
          .read(mobileCartProvider.notifier)
          .addItem(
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
      ref
          .read(mobileCartProvider.notifier)
          .addItem(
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
    final menuAsync = ref.watch(
      mobileOutletMenuProvider(widget.selectedOutlet.id),
    );
    final cart = ref.watch(mobileCartProvider);
    final tableQr = ref.watch(activeTableQrProvider);
    final currency = widget.selectedOutlet.currencyCode;
    final query = _query.trim().toLowerCase();

    final header = MenuHeader(
      outlet: widget.selectedOutlet,
      tableQr: tableQr,
      onChangeOutlet: _showOutletPicker,
      onLeaveTable: () {
        ref.read(activeTableQrProvider.notifier).state = null;
        ref.read(mobileCartProvider.notifier).clear();
      },
      onSearch: (value) => setState(() => _query = value),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: header),
              ...menuAsync.when(
                loading: () => const [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (e, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.errorGeneric(e.toString())),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: () => ref.invalidate(
                              mobileOutletMenuProvider(
                                widget.selectedOutlet.id,
                              ),
                            ),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                data: (menu) {
                  final items = menu.categories
                      .where(
                        (c) =>
                            _selectedCategoryId == null ||
                            c.id == _selectedCategoryId,
                      )
                      .expand((c) => c.items)
                      .where(
                        (i) =>
                            query.isEmpty ||
                            i.name.toLowerCase().contains(query) ||
                            (i.description?.toLowerCase().contains(query) ??
                                false),
                      )
                      .toList();
                  return [
                    if (query.isEmpty)
                      SliverToBoxAdapter(
                        child: MenuHighlights(
                          outletId: widget.selectedOutlet.id,
                          onOpenPromos: widget.onOpenPromos,
                          onOpenRewards: widget.onOpenRewards,
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: CategoryBar(
                        categories: menu.categories,
                        selectedId: _selectedCategoryId,
                        onSelected: (id) =>
                            setState(() => _selectedCategoryId = id),
                      ),
                    ),
                    if (items.isEmpty)
                      SliverToBoxAdapter(
                        child: RamuMascotEmptyState(
                          pose: RamuMascotPose.baristaWelcome,
                          message: query.isEmpty
                              ? l10n.menuEmpty
                              : l10n.menuNoMatch,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                mainAxisExtent: MenuItemCard.heightFor(context),
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, idx) => MenuItemCard(
                            item: items[idx],
                            currency: currency,
                            onTap: () => _onTapItem(items[idx]),
                          ),
                        ),
                      ),
                  ];
                },
              ),
            ],
          ),
        ),
        if (cart.lines.isNotEmpty)
          CartBar(
            count: cart.totalItems,
            total: CurrencyFormatter.formatMoney(
              cart.estimatedSubtotal,
              currency,
            ),
            onOpen: _openCheckout,
          ),
      ],
    );
  }
}
