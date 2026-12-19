import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../admin_providers.dart';

enum _InvTab { stock, recipes, pos, transfers }

class AdminInventoryView extends ConsumerStatefulWidget {
  const AdminInventoryView({
    required this.outlets,
    required this.activeOutlet,
    super.key,
  });

  final List<OutletDto> outlets;
  final OutletDto activeOutlet;

  @override
  ConsumerState<AdminInventoryView> createState() => _AdminInventoryViewState();
}

class _AdminInventoryViewState extends ConsumerState<AdminInventoryView> {
  _InvTab _tab = _InvTab.stock;
  String? _selectedMenuItemId;

  Future<void> _adjustStock(OutletStockDto stock) async {
    final l10n = RamuLocalizations.of(context);
    final input = await showDialog<_AdjustStockInput>(
      context: context,
      builder: (_) => _AdjustStockDialog(stockName: stock.name),
    );
    if (input == null || !mounted) {
      return;
    }
    try {
      await ref.read(ramuApiClientProvider).adjustInventory(
            outletId: widget.activeOutlet.id,
            inventoryItemId: stock.inventoryItemId,
            qtyDelta: input.delta,
            reason: input.reason,
            managerPin: input.pin,
          );
      ref.invalidate(adminOutletStockProvider(widget.activeOutlet.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.stockAdjustedToast(stock.name))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _addInventoryItem() async {
    final l10n = RamuLocalizations.of(context);
    final skuCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final reorderCtrl = TextEditingController(text: '100');
    final costCtrl = TextEditingController(text: '0.25');
    var itemType = 'ingredient';
    var unit = 'g';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.addInventoryItem),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: skuCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.skuLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.nameLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: itemType,
                    decoration: InputDecoration(
                      labelText: l10n.itemTypeLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'ingredient', child: Text('ingredient')),
                      DropdownMenuItem(value: 'packaging', child: Text('packaging')),
                      DropdownMenuItem(value: 'merch', child: Text('merch')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => itemType = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: unit,
                    decoration: InputDecoration(
                      labelText: l10n.unitLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'g', child: Text('g')),
                      DropdownMenuItem(value: 'ml', child: Text('ml')),
                      DropdownMenuItem(value: 'pcs', child: Text('pcs')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => unit = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reorderCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.reorderPointLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: costCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.unitCostLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ],
              ),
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
    final reorder = double.tryParse(reorderCtrl.text.trim()) ?? 0;
    final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
    skuCtrl.dispose();
    nameCtrl.dispose();
    reorderCtrl.dispose();
    costCtrl.dispose();

    if (ok != true || sku.isEmpty || name.isEmpty || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createInventoryItem(
            sku: sku,
            name: name,
            itemType: itemType,
            unit: unit,
            reorderPoint: reorder,
            unitCost: cost,
          );
      ref.invalidate(adminInventoryItemsProvider);
      ref.invalidate(adminOutletStockProvider(widget.activeOutlet.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemCreatedToast(name))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _addSupplier() async {
    final l10n = RamuLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addSupplierAction),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                controller: contactCtrl,
                decoration: InputDecoration(
                  labelText: l10n.contactNameLabel,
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
    );
    final name = nameCtrl.text.trim();
    final contact = contactCtrl.text.trim();
    nameCtrl.dispose();
    contactCtrl.dispose();
    if (ok != true || name.isEmpty || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createSupplier(
            name: name,
            contactName: contact,
          );
      ref.invalidate(adminSuppliersProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemCreatedToast(name))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _createPo(
    List<SupplierDto> suppliers,
    List<InventoryItemDto> items,
  ) async {
    if (suppliers.isEmpty || items.isEmpty) return;
    final l10n = RamuLocalizations.of(context);
    var supplierId = suppliers.first.id;
    var itemId = items.first.id;
    final qtyCtrl = TextEditingController(text: '500');
    final costCtrl = TextEditingController(text: '0.25');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.createPoAction),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: supplierId,
                  decoration: InputDecoration(
                    labelText: l10n.supplierLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final s in suppliers)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => supplierId = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: InputDecoration(
                    labelText: l10n.inventoryItemLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final i in items)
                      DropdownMenuItem(
                        value: i.id,
                        child: Text(
                          '${i.name} (${i.unit})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => itemId = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.qtyOrderedLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: costCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.unitCostLabel,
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
    final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
    final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
    qtyCtrl.dispose();
    costCtrl.dispose();
    if (ok != true || qty <= 0 || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createPurchaseOrder(
            outletId: widget.activeOutlet.id,
            supplierId: supplierId,
            inventoryItemId: itemId,
            qtyOrdered: qty,
            unitCost: cost,
          );
      ref.invalidate(adminPurchaseOrdersProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _createTransfer(List<InventoryItemDto> items) async {
    final l10n = RamuLocalizations.of(context);
    if (widget.outlets.length < 2 || items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.needTwoOutletsError)),
      );
      return;
    }
    var fromId = widget.outlets.first.id;
    var toId = widget.outlets[1].id;
    var itemId = items.first.id;
    final qtyCtrl = TextEditingController(text: '100');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.createTransferAction),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: fromId,
                  decoration: InputDecoration(
                    labelText: l10n.fromOutletLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final o in widget.outlets)
                      DropdownMenuItem(
                        value: o.id,
                        child: Text(o.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => fromId = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: toId,
                  decoration: InputDecoration(
                    labelText: l10n.toOutletLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final o in widget.outlets)
                      DropdownMenuItem(
                        value: o.id,
                        child: Text(o.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => toId = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: InputDecoration(
                    labelText: l10n.inventoryItemLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final i in items)
                      DropdownMenuItem(
                        value: i.id,
                        child: Text(
                          '${i.name} (${i.unit})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => itemId = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.qtyLabel,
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
    final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
    qtyCtrl.dispose();
    if (ok != true || qty <= 0 || !mounted) return;
    if (fromId == toId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.sameOutletError)),
      );
      return;
    }
    try {
      await ref.read(ramuApiClientProvider).createStockTransfer(
            fromOutletId: fromId,
            toOutletId: toId,
            inventoryItemId: itemId,
            qty: qty,
          );
      ref.invalidate(adminStockTransfersProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _addRecipe(
    String menuItemId,
    List<InventoryItemDto> items,
  ) async {
    if (items.isEmpty) return;
    final l10n = RamuLocalizations.of(context);
    var itemId = items.first.id;
    final qtyCtrl = TextEditingController(text: '18');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.addRecipeAction),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: InputDecoration(
                    labelText: l10n.inventoryItemLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final i in items)
                      DropdownMenuItem(
                        value: i.id,
                        child: Text(
                          '${i.name} (${i.unit})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => itemId = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.qtyRequiredLabel,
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
    final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
    qtyCtrl.dispose();
    if (ok != true || qty <= 0 || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createRecipe(
            menuItemId: menuItemId,
            inventoryItemId: itemId,
            qtyRequired: qty,
          );
      ref.invalidate(adminRecipesProvider(menuItemId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Widget _buildStockTab() {
    final l10n = RamuLocalizations.of(context);
    final stockAsync =
        ref.watch(adminOutletStockProvider(widget.activeOutlet.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _addInventoryItem,
              icon: const Icon(Icons.add),
              label: Text(l10n.addInventoryItem),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: stockAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (rows) => ListView.builder(
              itemCount: rows.length,
              itemBuilder: (context, idx) {
                final s = rows[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: s.lowStock
                        ? const RamuMascot(
                            pose: RamuMascotPose.inventoryAlert,
                            size: 44,
                            borderRadius: 10,
                          )
                        : null,
                    title: Text('${s.name} (${s.sku})'),
                    subtitle: Text(
                      '${s.qtyOnHand} ${s.unit} • ${l10n.reorderPointLabel}: ${s.reorderPoint} ${s.unit}',
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: s.lowStock
                              ? Colors.red.shade100
                              : Colors.green.shade100,
                          label: Text(
                            s.lowStock ? l10n.lowStockBadge : l10n.inStockBadge,
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _adjustStock(s),
                          child: Text(l10n.adjustStockAction),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipesTab() {
    final l10n = RamuLocalizations.of(context);
    final menuAsync = ref.watch(adminOutletMenuProvider(widget.activeOutlet.id));
    final items = ref.watch(adminInventoryItemsProvider).valueOrNull ??
        const <InventoryItemDto>[];
    final invNameById = <String, String>{
      for (final i in items) i.id: '${i.name} (${i.unit})',
    };

    return menuAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
      data: (menu) {
        final menuItems = menu.categories.expand((c) => c.items).toList();
        if (menuItems.isEmpty) {
          return Center(child: Text(l10n.menuEmpty));
        }
        final activeId = _selectedMenuItemId ?? menuItems.first.id;
        final recipesAsync = ref.watch(adminRecipesProvider(activeId));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: activeId,
                    decoration: InputDecoration(
                      labelText: l10n.selectMenuItem,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final mi in menuItems)
                        DropdownMenuItem(
                          value: mi.id,
                          child: Text(mi.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedMenuItemId = v),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _addRecipe(activeId, items),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addRecipeAction),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: recipesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text(l10n.errorGeneric(e.toString()))),
                data: (recipes) {
                  if (recipes.isEmpty) {
                    return RamuMascotEmptyState(
                      pose: RamuMascotPose.baristaWelcome,
                      message: l10n.recipesEmpty,
                      mascotSize: 92,
                    );
                  }
                  return ListView.builder(
                    itemCount: recipes.length,
                    itemBuilder: (context, idx) {
                      final r = recipes[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            invNameById[r.inventoryItemId] ?? r.inventoryItemId,
                          ),
                          subtitle: Text('${l10n.qtyRequiredLabel}: ${r.qtyRequired}'),
                          trailing: IconButton(
                            tooltip: l10n.deleteAction,
                            onPressed: () async {
                              await ref
                                  .read(ramuApiClientProvider)
                                  .deleteRecipe(r.id);
                              ref.invalidate(adminRecipesProvider(activeId));
                            },
                            icon: const Icon(Icons.delete_outline),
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
      },
    );
  }

  Widget _buildPosTab() {
    final l10n = RamuLocalizations.of(context);
    final suppliers = ref.watch(adminSuppliersProvider).valueOrNull ??
        const <SupplierDto>[];
    final items = ref.watch(adminInventoryItemsProvider).valueOrNull ??
        const <InventoryItemDto>[];
    final posAsync = ref.watch(adminPurchaseOrdersProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _addSupplier,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(l10n.addSupplierAction),
            ),
            FilledButton.icon(
              onPressed: () => _createPo(suppliers, items),
              icon: const Icon(Icons.add),
              label: Text(l10n.createPoAction),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: posAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (pos) {
              if (pos.isEmpty) {
                return RamuMascotEmptyState(
                  pose: RamuMascotPose.inventoryPoReceived,
                  message: l10n.poEmpty,
                  mascotSize: 92,
                );
              }
              return ListView.builder(
                itemCount: pos.length,
                itemBuilder: (context, idx) {
                  final po = pos[idx];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(po.poNumber),
                      subtitle: Text(
                        '${po.status} • ${CurrencyFormatter.formatMoney(po.totalCost, widget.activeOutlet.currencyCode)}',
                      ),
                      trailing: po.status == 'ordered'
                          ? FilledButton(
                              onPressed: () async {
                                await ref
                                    .read(ramuApiClientProvider)
                                    .receivePurchaseOrder(po.id);
                                ref.invalidate(adminPurchaseOrdersProvider);
                                ref.invalidate(
                                  adminOutletStockProvider(widget.activeOutlet.id),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.poReceivedToast(po.poNumber),
                                    ),
                                  ),
                                );
                              },
                              child: Text(l10n.receiveAction),
                            )
                          : Chip(label: Text(po.status)),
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

  Widget _buildTransfersTab() {
    final l10n = RamuLocalizations.of(context);
    final items = ref.watch(adminInventoryItemsProvider).valueOrNull ??
        const <InventoryItemDto>[];
    final transfersAsync = ref.watch(adminStockTransfersProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => _createTransfer(items),
              icon: const Icon(Icons.swap_horiz),
              label: Text(l10n.createTransferAction),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: transfersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (transfers) {
              if (transfers.isEmpty) {
                return RamuMascotEmptyState(
                  pose: RamuMascotPose.deliveryTransfer,
                  message: l10n.transfersEmpty,
                  mascotSize: 92,
                );
              }
              return ListView.builder(
                itemCount: transfers.length,
                itemBuilder: (context, idx) {
                  final tr = transfers[idx];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(tr.transferNumber),
                      subtitle: Text(tr.status),
                      trailing: switch (tr.status) {
                        'draft' => FilledButton.tonal(
                            onPressed: () async {
                              await ref
                                  .read(ramuApiClientProvider)
                                  .shipStockTransfer(tr.id);
                              ref.invalidate(adminStockTransfersProvider);
                            },
                            child: Text(l10n.shipAction),
                          ),
                        'in_transit' => FilledButton(
                            onPressed: () async {
                              await ref
                                  .read(ramuApiClientProvider)
                                  .receiveStockTransfer(tr.id);
                              ref.invalidate(adminStockTransfersProvider);
                            },
                            child: Text(l10n.receiveAction),
                          ),
                        _ => Chip(label: Text(tr.status)),
                      },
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

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<_InvTab>(
            segments: [
              ButtonSegment(value: _InvTab.stock, label: Text(l10n.invTabStock)),
              ButtonSegment(
                value: _InvTab.recipes,
                label: Text(l10n.invTabRecipes),
              ),
              ButtonSegment(value: _InvTab.pos, label: Text(l10n.invTabPos)),
              ButtonSegment(
                value: _InvTab.transfers,
                label: Text(l10n.invTabTransfers),
              ),
            ],
            selected: <_InvTab>{_tab},
            onSelectionChanged: (sel) => setState(() => _tab = sel.first),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: switch (_tab) {
              _InvTab.stock => _buildStockTab(),
              _InvTab.recipes => _buildRecipesTab(),
              _InvTab.pos => _buildPosTab(),
              _InvTab.transfers => _buildTransfersTab(),
            },
          ),
        ],
      ),
    );
  }
}

class _AdjustStockInput {
  const _AdjustStockInput({
    required this.delta,
    required this.reason,
    required this.pin,
  });

  final double delta;
  final String reason;
  final String pin;
}

class _AdjustStockDialog extends StatefulWidget {
  const _AdjustStockDialog({required this.stockName});

  final String stockName;

  @override
  State<_AdjustStockDialog> createState() => _AdjustStockDialogState();
}

class _AdjustStockDialogState extends State<_AdjustStockDialog> {
  final TextEditingController _deltaCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _deltaCtrl.dispose();
    _reasonCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    return AlertDialog(
      title: Text('${l10n.adjustStockTitle} — ${widget.stockName}'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _deltaCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.qtyDeltaLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reasonCtrl,
              decoration: InputDecoration(
                labelText: l10n.reasonLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.managerPinLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final delta = double.tryParse(_deltaCtrl.text.trim());
            final reason = _reasonCtrl.text.trim();
            final pin = _pinCtrl.text.trim();
            if (delta == null || reason.isEmpty || pin.isEmpty) {
              return;
            }
            Navigator.of(context).pop(
              _AdjustStockInput(delta: delta, reason: reason, pin: pin),
            );
          },
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
