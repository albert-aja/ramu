import 'package:flutter/material.dart';
import 'package:ramu_core/ramu_core.dart';

class ModifierSelectionResult {
  const ModifierSelectionResult({
    required this.qty,
    required this.selectedModifiers,
    this.notes,
  });

  final int qty;
  final List<ModifierOptionDto> selectedModifiers;
  final String? notes;
}

class ModifierPickerDialog extends StatefulWidget {
  const ModifierPickerDialog({
    required this.item,
    required this.currencyCode,
    super.key,
  });

  final MenuItemDto item;
  final String currencyCode;

  @override
  State<ModifierPickerDialog> createState() => _ModifierPickerDialogState();
}

class _ModifierPickerDialogState extends State<ModifierPickerDialog> {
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

    return AlertDialog(
      title: Text('${widget.item.name} — ${l10n.modifiersTitle}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: l10n.itemNotesLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final selected = widget.item.modifiers
                .where((m) => _selectedIds.contains(m.id))
                .toList();
            Navigator.of(context).pop(
              ModifierSelectionResult(
                qty: _qty,
                selectedModifiers: selected,
                notes: _notesController.text.trim(),
              ),
            );
          },
          child: Text(l10n.addToOrder),
        ),
      ],
    );
  }
}
