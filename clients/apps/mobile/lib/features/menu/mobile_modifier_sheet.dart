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

    final theme = Theme.of(context);
    final item = widget.item;
    String money(double value) =>
        CurrencyFormatter.formatMoney(value, widget.currencyCode);
    final selected = item.modifiers
        .where((m) => _selectedIds.contains(m.id))
        .toList();
    final total =
        _qty *
        selected.fold<double>(
          item.effectivePrice,
          (sum, m) => sum + m.priceDelta,
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamuStorageImage(
                    storagePath: item.imageStoragePath,
                    defaultBucket: RamuStorageBuckets.menuImages,
                    width: double.infinity,
                    height: 180,
                    borderRadius: BorderRadius.circular(RamuTheme.radius),
                    fallbackIcon: Icons.restaurant_menu,
                    fallbackIconSize: 48,
                    semanticLabel: item.name,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        money(item.effectivePrice),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  if (item.description?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  for (final entry in grouped.entries) ...[
                    const SizedBox(height: 16),
                    Text(entry.key, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final mod in entry.value)
                          FilterChip(
                            label: Text(
                              mod.priceDelta == 0
                                  ? mod.name
                                  : '${mod.name}  +${money(mod.priceDelta)}',
                            ),
                            selected: _selectedIds.contains(mod.id),
                            onSelected: (checked) => setState(() {
                              if (checked) {
                                _selectedIds.add(mod.id);
                              } else {
                                _selectedIds.remove(mod.id);
                              }
                            }),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(labelText: l10n.itemNotesLabel),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 20, 14),
            child: Row(
              children: [
                IconButton(
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_qty', style: theme.textTheme.titleMedium),
                IconButton(
                  onPressed: () => setState(() => _qty++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        MobileModifierSelection(
                          qty: _qty,
                          selectedModifiers: selected,
                          notes: _notesController.text.trim(),
                        ),
                      );
                    },
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [Text(l10n.addToOrder), Text(money(total))],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
