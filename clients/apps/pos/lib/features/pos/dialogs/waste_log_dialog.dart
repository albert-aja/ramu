import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../pos_providers.dart';

class WasteLogDialog extends ConsumerStatefulWidget {
  const WasteLogDialog({required this.outletId, super.key});

  final String outletId;

  @override
  ConsumerState<WasteLogDialog> createState() => _WasteLogDialogState();
}

class _WasteLogDialogState extends ConsumerState<WasteLogDialog> {
  String? _selectedItemId;
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _qtyController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit(List<InventoryItemDto> items) async {
    final l10n = RamuLocalizations.of(context);
    final selectedId = _selectedItemId ?? (items.isNotEmpty ? items.first.id : null);
    final qty = double.tryParse(_qtyController.text.trim());
    final reason = _reasonController.text.trim();

    if (selectedId == null || qty == null || qty <= 0 || reason.isEmpty) {
      setState(() => _error = l10n.invalidNumberError);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref.read(ramuApiClientProvider).logWaste(
            outletId: widget.outletId,
            inventoryItemId: selectedId,
            qty: qty,
            reason: reason,
          );
      final name = items.firstWhere((e) => e.id == selectedId).name;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wasteLoggedSuccess(name))),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final itemsAsync = ref.watch(posInventoryItemsProvider);

    return AlertDialog(
      title: Text(l10n.logWasteTitle),
      content: SizedBox(
        width: 400,
        child: itemsAsync.when(
          loading: () => const SizedBox(
            height: 80,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text(l10n.errorGeneric(e.toString())),
          data: (items) {
            if (items.isEmpty) {
              return Text(l10n.noInventoryItems);
            }
            final currentId = _selectedItemId ?? items.first.id;
            final current = items.firstWhere(
              (e) => e.id == currentId,
              orElse: () => items.first,
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: current.id,
                  items: items
                      .map(
                        (it) => DropdownMenuItem<String>(
                          value: it.id,
                          child: Text('${it.name} (${it.unit})'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedItemId = val),
                  decoration: InputDecoration(
                    labelText: l10n.inventoryItemLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _qtyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.wasteQtyLabel(current.unit),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _reasonController,
                  decoration: InputDecoration(
                    labelText: l10n.reasonLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submitting || !itemsAsync.hasValue || itemsAsync.value!.isEmpty
              ? null
              : () => _submit(itemsAsync.value!),
          child: Text(l10n.submit),
        ),
      ],
    );
  }
}
