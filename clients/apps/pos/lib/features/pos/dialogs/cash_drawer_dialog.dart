import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../pos_providers.dart';

class CashDrawerDialog extends ConsumerStatefulWidget {
  const CashDrawerDialog({
    required this.outletId,
    required this.currencyCode,
    required this.activeSession,
    super.key,
  });

  final String outletId;
  final String currencyCode;
  final CashSessionDto? activeSession;

  @override
  ConsumerState<CashDrawerDialog> createState() => _CashDrawerDialogState();
}

class _CashDrawerDialogState extends ConsumerState<CashDrawerDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = RamuLocalizations.of(context);
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount < 0) {
      setState(() => _error = l10n.invalidNumberError);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final api = ref.read(ramuApiClientProvider);
      if (widget.activeSession == null) {
        await api.openCashSession(
          outletId: widget.outletId,
          openingFloat: amount,
          notes: _notesController.text.trim(),
        );
        ref.invalidate(activeCashSessionProvider(widget.outletId));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.drawerOpenedSuccess)),
        );
        Navigator.of(context).pop();
      } else {
        final closed = await api.closeCashSession(
          sessionId: widget.activeSession!.id,
          actualCash: amount,
          notes: _notesController.text.trim(),
        );
        ref.invalidate(activeCashSessionProvider(widget.outletId));
        if (!mounted) return;
        final expected = CurrencyFormatter.formatMoney(
          closed.expectedCash ?? 0,
          widget.currencyCode,
        );
        final actual = CurrencyFormatter.formatMoney(
          closed.actualCash ?? 0,
          widget.currencyCode,
        );
        final variance = CurrencyFormatter.formatMoney(
          closed.variance ?? 0,
          widget.currencyCode,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.drawerClosedSummary(expected, actual, variance)),
          ),
        );
        Navigator.of(context).pop();
      }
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
    final isOpen = widget.activeSession != null;

    return AlertDialog(
      title: Text(isOpen ? l10n.closeCashDrawerTitle : l10n.openCashDrawerTitle),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isOpen) ...[
              Text(
                '${l10n.openingFloatLabel}: ${CurrencyFormatter.formatMoney(widget.activeSession!.openingFloat, widget.currencyCode)}',
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isOpen ? l10n.actualCashLabel : l10n.openingFloatLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.drawerNotesLabel,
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
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(isOpen ? l10n.closeDrawerAction : l10n.openDrawerAction),
        ),
      ],
    );
  }
}
