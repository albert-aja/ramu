import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../admin_providers.dart';

class AdminMenuView extends ConsumerWidget {
  const AdminMenuView({required this.outlet, super.key});

  final OutletDto outlet;

  Future<void> _toggleAvailability(
    BuildContext context,
    WidgetRef ref,
    MenuItemDto item,
    bool value,
  ) async {
    final l10n = RamuLocalizations.of(context);
    try {
      await ref.read(ramuApiClientProvider).updateOutletMenuAvailability(
            outletId: outlet.id,
            menuItemId: item.id,
            isAvailable: value,
            priceOverride: item.hasPriceOverride ? item.effectivePrice : null,
          );
      ref.invalidate(adminOutletMenuProvider(outlet.id));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.overrideUpdatedToast)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _editPriceOverride(
    BuildContext context,
    WidgetRef ref,
    MenuItemDto item,
  ) async {
    final l10n = RamuLocalizations.of(context);
    final controller = TextEditingController(
      text: item.hasPriceOverride ? item.effectivePrice.toStringAsFixed(0) : '',
    );
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${item.name} — ${l10n.priceOverrideLabel}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.priceOverrideLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('clear'),
            child: Text(l10n.clearOverrideAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop('save'),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) {
      controller.dispose();
      return;
    }
    final overrideVal = action == 'clear'
        ? null
        : double.tryParse(controller.text.trim());
    controller.dispose();

    try {
      await ref.read(ramuApiClientProvider).updateOutletMenuAvailability(
            outletId: outlet.id,
            menuItemId: item.id,
            isAvailable: item.isAvailable,
            priceOverride: overrideVal,
          );
      ref.invalidate(adminOutletMenuProvider(outlet.id));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.overrideUpdatedToast)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _editDailyCap(
    BuildContext context,
    WidgetRef ref,
    MenuItemDto item,
  ) async {
    final l10n = RamuLocalizations.of(context);
    var input = item.portionsLeft?.toString() ?? '';
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${item.name} — ${l10n.dailyCapAction}'),
        content: TextFormField(
          initialValue: input,
          onChanged: (v) => input = v,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.dailyCapFieldLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          if (item.portionsLeft != null)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('remove'),
              child: Text(l10n.dailyCapRemoveAction),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop('save'),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final portions = int.tryParse(input.trim());
    if (action == null ||
        (action == 'save' && (portions == null || portions < 0)) ||
        !context.mounted) {
      return;
    }

    try {
      final api = ref.read(ramuApiClientProvider);
      if (action == 'remove') {
        await api.removeDailyCap(outletId: outlet.id, menuItemId: item.id);
      } else {
        await api.setDailyCap(
          outletId: outlet.id,
          menuItemId: item.id,
          portionsLeft: portions!,
        );
      }
      ref.invalidate(adminOutletMenuProvider(outlet.id));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.dailyCapUpdatedToast)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _addMenuItem(
    BuildContext context,
    WidgetRef ref,
    List<MenuCategoryDto> categories,
  ) async {
    if (categories.isEmpty) return;
    final l10n = RamuLocalizations.of(context);
    final skuCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    var categoryId = categories.first.id;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.addMenuItemAction),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: categoryId,
                  decoration: InputDecoration(
                    labelText: l10n.categoryLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => categoryId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: skuCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.skuLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.nameLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.basePriceLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final sku = skuCtrl.text.trim();
    final name = nameCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text.trim());
    skuCtrl.dispose();
    nameCtrl.dispose();
    priceCtrl.dispose();

    if (saved != true || sku.isEmpty || name.isEmpty || price == null || !context.mounted) {
      return;
    }
    try {
      await ref.read(ramuApiClientProvider).createMenuItem(
            categoryId: categoryId,
            sku: sku,
            name: name,
            basePrice: price,
          );
      ref.invalidate(adminOutletMenuProvider(outlet.id));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemCreatedToast(name))),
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
    final menuAsync = ref.watch(adminOutletMenuProvider(outlet.id));

    return menuAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
      data: (menu) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${l10n.adminNavMenu} — ${outlet.code}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                FilledButton.icon(
                  onPressed: () => _addMenuItem(context, ref, menu.categories),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addMenuItemAction),
                ),
                IconButton(
                  tooltip: l10n.refresh,
                  onPressed: () =>
                      ref.invalidate(adminOutletMenuProvider(outlet.id)),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final cat in menu.categories) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        cat.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    for (final item in cat.items)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: !item.isAvailable
                              ? const RamuMascot(
                                  pose: RamuMascotPose.kitchenSoldOut,
                                  size: 44,
                                  borderRadius: 10,
                                )
                              : null,
                          title: Text(item.name),
                          subtitle: Text(
                            '${l10n.basePriceLabel}: ${CurrencyFormatter.formatMoney(item.basePrice, outlet.currencyCode)}'
                            '${item.hasPriceOverride ? ' • ${l10n.priceOverrideLabel}: ${CurrencyFormatter.formatMoney(item.effectivePrice, outlet.currencyCode)}' : ''}'
                            '${item.portionsLeft != null ? ' • ${l10n.portionsLeftToday(item.portionsLeft!)}' : ''}',
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              OutlinedButton(
                                onPressed: () =>
                                    _editPriceOverride(context, ref, item),
                                child: Text(l10n.priceOverrideLabel),
                              ),
                              OutlinedButton(
                                onPressed: () =>
                                    _editDailyCap(context, ref, item),
                                child: Text(l10n.dailyCapAction),
                              ),
                              Switch(
                                value: item.isAvailable,
                                onChanged: (val) => _toggleAvailability(
                                  context,
                                  ref,
                                  item,
                                  val,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
