import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../../shared/l10n_helpers.dart';
import '../pos_providers.dart';

class _EditableLeg {
  _EditableLeg({required this.method, required double initialAmount})
      : amountController = TextEditingController(
          text: initialAmount == initialAmount.roundToDouble()
              ? initialAmount.toInt().toString()
              : initialAmount.toStringAsFixed(2),
        ),
        refController = TextEditingController();

  PaymentMethod method;
  final TextEditingController amountController;
  final TextEditingController refController;

  double get amount => double.tryParse(amountController.text.trim()) ?? 0;

  void dispose() {
    amountController.dispose();
    refController.dispose();
  }
}

class SplitPaymentDialog extends ConsumerStatefulWidget {
  const SplitPaymentDialog({
    required this.order,
    required this.outletId,
    super.key,
  });

  final OrderDto order;
  final String outletId;

  @override
  ConsumerState<SplitPaymentDialog> createState() => _SplitPaymentDialogState();
}

class _SplitPaymentDialogState extends ConsumerState<SplitPaymentDialog> {
  late final String _idempotencyKey;
  late final List<_EditableLeg> _legs;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = IdempotencyKey.generate();
    _legs = <_EditableLeg>[
      _EditableLeg(
        method: PaymentMethod.cash,
        initialAmount: widget.order.totalAmount,
      ),
    ];
  }

  @override
  void dispose() {
    for (final leg in _legs) {
      leg.dispose();
    }
    super.dispose();
  }

  double get _allocated => _legs.fold<double>(0, (acc, l) => acc + l.amount);

  double get _remaining => widget.order.totalAmount - _allocated;

  bool get _isBalanced => _remaining.abs() < 0.009 && _legs.every((l) => l.amount > 0);

  void _addLeg() {
    final rem = _remaining > 0 ? _remaining : 0.0;
    setState(() {
      _legs.add(_EditableLeg(method: PaymentMethod.ewalletQr, initialAmount: rem));
    });
  }

  void _fillRemaining(int index) {
    final others = _legs
        .asMap()
        .entries
        .where((e) => e.key != index)
        .fold<double>(0, (acc, e) => acc + e.value.amount);
    final needed = (widget.order.totalAmount - others).clamp(0.0, double.infinity);
    setState(() {
      _legs[index].amountController.text = needed == needed.roundToDouble()
          ? needed.toInt().toString()
          : needed.toStringAsFixed(2);
    });
  }

  Future<void> _capture() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final hasCash = _legs.any((l) => l.method == PaymentMethod.cash);
      final activeSession =
          ref.read(activeCashSessionProvider(widget.outletId)).valueOrNull;
      final payloads = _legs
          .map(
            (l) => PaymentLegPayload(
              method: l.method,
              amount: l.amount,
              externalRef: l.refController.text.trim(),
            ),
          )
          .toList();

      final result = await ref.read(ramuApiClientProvider).capturePayment(
            orderId: widget.order.id,
            idempotencyKey: _idempotencyKey,
            cashSessionId: hasCash && activeSession != null && activeSession.isOpen
                ? activeSession.id
                : null,
            payments: payloads,
          );

      if (!mounted) return;
      Navigator.of(context).pop(result);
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
    final currency = widget.order.currencyCode;

    return AlertDialog(
      title: Text(l10n.paymentTitle(widget.order.displayCode)),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryRow(
                label: l10n.subtotalLabel,
                value: CurrencyFormatter.formatMoney(widget.order.subtotalAmount, currency),
              ),
              if (widget.order.discountAmount > 0)
                _SummaryRow(
                  label: l10n.discountLabel,
                  value: '-${CurrencyFormatter.formatMoney(widget.order.discountAmount, currency)}',
                ),
              _SummaryRow(
                label: l10n.taxLabel,
                value: CurrencyFormatter.formatMoney(widget.order.taxAmount, currency),
              ),
              const Divider(),
              _SummaryRow(
                label: l10n.totalDueLabel,
                value: CurrencyFormatter.formatMoney(widget.order.totalAmount, currency),
                bold: true,
              ),
              _SummaryRow(
                label: l10n.remainingDueLabel,
                value: CurrencyFormatter.formatMoney(_remaining, currency),
                valueColor: _isBalanced
                    ? Colors.green.shade700
                    : Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _legs.length; i++) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<PaymentMethod>(
                                isExpanded: true,
                                initialValue: _legs[i].method,
                                items: PaymentMethod.values
                                    .map(
                                      (m) => DropdownMenuItem<PaymentMethod>(
                                        value: m,
                                        child: Text(
                                          l10n.paymentMethodLabel(m),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _legs[i].method = val);
                                  }
                                },
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _legs[i].amountController,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: l10n.amountLabel,
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_legs.length > 1)
                              IconButton(
                                tooltip: l10n.removeLeg,
                                onPressed: () => setState(() {
                                  final removed = _legs.removeAt(i);
                                  removed.dispose();
                                }),
                                icon: const Icon(Icons.delete_outline),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _legs[i].refController,
                                decoration: InputDecoration(
                                  labelText: l10n.externalRefLabel,
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => _fillRemaining(i),
                              child: Text(l10n.fillRemaining),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _addLeg,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addPaymentMethod),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.errorGeneric(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: (!_submitting && _isBalanced) ? _capture : null,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.capturePayment),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            value,
            style: valueColor != null ? style?.copyWith(color: valueColor) : style,
          ),
        ],
      ),
    );
  }
}

Future<void> showPaymentSuccessDialog(
  BuildContext context,
  PaymentCaptureResultDto result,
  String currencyCode,
) {
  final l10n = RamuLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('${l10n.paymentSuccessTitle} — ${result.displayCode}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: RamuMascot(
                pose: RamuMascotPose.cashierSuccess,
                size: 88,
                borderRadius: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.totalDueLabel}: ${CurrencyFormatter.formatMoney(result.totalPaid, currencyCode)}',
            ),
            const SizedBox(height: 6),
            Text(l10n.pointsEarnedMessage(result.pointsEarned)),
            if (result.lowStockAlerts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const RamuMascot(
                    pose: RamuMascotPose.inventoryAlert,
                    size: 36,
                    borderRadius: 8,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.lowStockAlertsTitle,
                      style: Theme.of(ctx)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: Theme.of(ctx).colorScheme.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final alert in result.lowStockAlerts)
                Text(
                  l10n.lowStockItemLine(
                    alert.name,
                    alert.sku,
                    alert.qtyAfter.toStringAsFixed(1),
                    alert.reorderPoint.toStringAsFixed(1),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}
