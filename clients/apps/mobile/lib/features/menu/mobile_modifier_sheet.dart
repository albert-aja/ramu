import 'package:flutter/material.dart';
import 'package:ramu_core/ramu_core.dart';

class MobileModifierSelection {
  const MobileModifierSelection({
    required this.qty,
    required this.selectedModifiers,
    this.notes,
  });

  final int qty;
  final List<ModifierOptionDto> selectedModifiers;
  final String? notes;
}

class MobileModifierSheet extends StatefulWidget {
  const MobileModifierSheet({
    required this.item,
    required this.currencyCode,
    super.key,
  });

  final MenuItemDto item;
  final String currencyCode;

  @override
  State<MobileModifierSheet> createState() => _MobileModifierSheetState();
}

class _MobileModifierSheetState extends State<MobileModifierSheet> {
  final Set<String> _selectedIds = <String>{};
  final TextEditingController _notesController = TextEditingController();
  int _qty = 1;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final grouped = <String, List<ModifierOptionDto>>{};
    for (final mod in widget.item.modifiers) {
      grouped.putIfAbsent(mod.groupName, () => <ModifierOptionDto>[]).add(mod);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RamuStorageImage(
                  storagePath: widget.item.imageStoragePath,
                  defaultBucket: RamuStorageBuckets.menuImages,
                  width: 64,
                  height: 64,
                  borderRadius: BorderRadius.circular(10),
                  fallbackIcon: Icons.local_cafe_outlined,
                  semanticLabel: widget.item.name,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (widget.item.description != null &&
                          widget.item.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.item.description!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.modifiersTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final entry in grouped.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 2),
                child: Text(
                  entry.key.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              for (final mod in entry.value)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _selectedIds.contains(mod.id),
                  title: Text(mod.name),
                  secondary: mod.priceDelta == 0
                      ? null
                      : Text(
                          '+${CurrencyFormatter.formatMoney(mod.priceDelta, widget.currencyCode)}',
                        ),
                  onChanged: (checked) {
                    setState(() {
                      if (checked ?? false) {
                        _selectedIds.add(mod.id);
                      } else {
                        _selectedIds.remove(mod.id);
                      }
                    });
                  },
                ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Text(l10n.qtyLabel),
                const Spacer(),
                IconButton(
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_qty', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  onPressed: () => setState(() => _qty++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.itemNotesLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final selected = widget.item.modifiers
                    .where((m) => _selectedIds.contains(m.id))
                    .toList();
                Navigator.of(context).pop(
                  MobileModifierSelection(
                    qty: _qty,
                    selectedModifiers: selected,
                    notes: _notesController.text.trim(),
                  ),
                );
              },
              child: Text(l10n.addToOrder),
            ),
          ],
        ),
      ),
    );
  }
}
