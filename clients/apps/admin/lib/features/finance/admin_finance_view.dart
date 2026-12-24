import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/admin_l10n_helpers.dart';
import '../admin_providers.dart';
import 'admin_performance_tab.dart';

class AdminFinanceView extends ConsumerWidget {
  const AdminFinanceView({
    required this.outlets,
    required this.defaultOutlet,
    super.key,
  });

  final List<OutletDto> outlets;
  final OutletDto defaultOutlet;

  Future<void> _openAddEntryDialog(BuildContext context, WidgetRef ref) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _AddLedgerEntryDialog(outlets: outlets, defaultOutlet: defaultOutlet),
    );
    if (saved == true && context.mounted) {
      ref.invalidate(adminPnlProvider);
      ref.invalidate(adminFinanceLedgerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(RamuLocalizations.of(context).entryRecordedToast),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final range = ref.watch(adminPnlRangeProvider);
    final pnlAsync = ref.watch(adminPnlProvider);
    final ledgerAsync = ref.watch(adminFinanceLedgerProvider);
    final currency = defaultOutlet.currencyCode;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: range.fromDate,
                    firstDate: DateTime(2024),
                    lastDate: range.toDate,
                  );
                  if (picked != null) {
                    ref.read(adminPnlRangeProvider.notifier).state =
                        AdminDateRange(fromDate: picked, toDate: range.toDate);
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('${l10n.fromDateLabel}: ${range.fromIso}'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: range.toDate,
                    firstDate: range.fromDate,
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    ref
                        .read(adminPnlRangeProvider.notifier)
                        .state = AdminDateRange(
                      fromDate: range.fromDate,
                      toDate: picked,
                    );
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('${l10n.toDateLabel}: ${range.toIso}'),
              ),
              IconButton(
                tooltip: l10n.refresh,
                onPressed: () {
                  ref.invalidate(adminPnlProvider);
                  ref.invalidate(adminFinanceLedgerProvider);
                  ref.invalidate(adminPerformanceProvider);
                },
                icon: const Icon(Icons.refresh),
              ),
              FilledButton.icon(
                onPressed: () => _openAddEntryDialog(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.addLedgerEntry),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(text: l10n.financeTabPnl),
                      Tab(text: l10n.financeTabPerformance),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),
                            pnlAsync.when(
                              loading: () => const LinearProgressIndicator(),
                              error: (e, _) =>
                                  Text(l10n.errorGeneric(e.toString())),
                              data: (pnl) {
                                final maxCat = pnl.breakdown.fold<double>(
                                  1,
                                  (acc, r) =>
                                      r.totalAmount > acc ? r.totalAmount : acc,
                                );
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 12,
                                      children: [
                                        _KpiCard(
                                          label: l10n.totalIncome,
                                          value: CurrencyFormatter.formatMoney(
                                            pnl.totalIncome,
                                            currency,
                                          ),
                                          color: Colors.green.shade700,
                                        ),
                                        _KpiCard(
                                          label: l10n.totalExpense,
                                          value: CurrencyFormatter.formatMoney(
                                            pnl.totalExpense,
                                            currency,
                                          ),
                                          color: Colors.red.shade700,
                                        ),
                                        _KpiCard(
                                          label: l10n.netProfit,
                                          value: CurrencyFormatter.formatMoney(
                                            pnl.netProfit,
                                            currency,
                                          ),
                                          color: pnl.netProfit >= 0
                                              ? Colors.blue.shade800
                                              : Colors.red.shade800,
                                          mascotPose:
                                              RamuMascotPose.managerFinance,
                                        ),
                                      ],
                                    ),
                                    if (pnl.breakdown.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      Card(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                l10n.pnlBreakdownTitle,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleSmall,
                                              ),
                                              const SizedBox(height: 6),
                                              for (final row
                                                  in pnl.breakdown) ...[
                                                Row(
                                                  children: [
                                                    SizedBox(
                                                      width: 140,
                                                      child: Text(
                                                        '${row.entryType == 'income' ? l10n.entryTypeIncome : l10n.entryTypeExpense} • ${row.category}',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: LinearProgressIndicator(
                                                        value:
                                                            (row.totalAmount /
                                                                    maxCat)
                                                                .clamp(
                                                                  0.0,
                                                                  1.0,
                                                                ),
                                                        color:
                                                            row.entryType ==
                                                                'income'
                                                            ? Colors.green
                                                            : Colors.redAccent,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Text(
                                                      CurrencyFormatter.formatMoney(
                                                        row.totalAmount,
                                                        currency,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.ledgerTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: ledgerAsync.when(
                                loading: () => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                error: (e, _) => Center(
                                  child: Text(l10n.errorGeneric(e.toString())),
                                ),
                                data: (entries) {
                                  if (entries.isEmpty) {
                                    return RamuMascotEmptyState(
                                      pose: RamuMascotPose.managerFinance,
                                      message: l10n.pnlEmpty,
                                      mascotSize: 92,
                                    );
                                  }
                                  return ListView.builder(
                                    itemCount: entries.length,
                                    itemBuilder: (context, idx) {
                                      final e = entries[idx];
                                      return Card(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: ListTile(
                                          leading: Icon(
                                            e.isIncome
                                                ? Icons.arrow_downward
                                                : Icons.arrow_upward,
                                            color: e.isIncome
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                          ),
                                          title: Text(
                                            '${e.category} ${e.description != null ? '— ${e.description}' : ''}',
                                          ),
                                          subtitle: Text(e.entryDate),
                                          trailing: Text(
                                            '${e.isIncome ? '+' : '-'}${CurrencyFormatter.formatMoney(e.amount, e.currencyCode)}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: e.isIncome
                                                  ? Colors.green.shade700
                                                  : Colors.red.shade700,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        AdminPerformanceTab(currency: currency),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
    this.mascotPose,
  });

  final String label;
  final String value;
  final Color color;
  final RamuMascotPose? mascotPose;

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
    return SizedBox(
      width: 270,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: mascotPose != null
              ? Row(
                  children: [
                    Expanded(child: textBlock),
                    const SizedBox(width: 8),
                    RamuMascot(pose: mascotPose!, size: 48, borderRadius: 10),
                  ],
                )
              : textBlock,
        ),
      ),
    );
  }
}

class _AddLedgerEntryDialog extends ConsumerStatefulWidget {
  const _AddLedgerEntryDialog({
    required this.outlets,
    required this.defaultOutlet,
  });

  final List<OutletDto> outlets;
  final OutletDto defaultOutlet;

  @override
  ConsumerState<_AddLedgerEntryDialog> createState() =>
      _AddLedgerEntryDialogState();
}

class _AddLedgerEntryDialogState extends ConsumerState<_AddLedgerEntryDialog> {
  late String _outletId;
  String _entryType = 'expense';
  final TextEditingController _categoryController = TextEditingController(
    text: 'utilities',
  );
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _outletId = widget.defaultOutlet.id;
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = RamuLocalizations.of(context);
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null ||
        amount <= 0 ||
        _categoryController.text.trim().isEmpty) {
      setState(() => _error = l10n.invalidNumberError);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(ramuApiClientProvider)
          .createFinanceLedgerEntry(
            outletId: _outletId,
            entryType: _entryType,
            category: _categoryController.text.trim(),
            amount: amount,
            currencyCode: widget.defaultOutlet.currencyCode,
            entryDate: fmtDate(DateTime.now()),
            description: _descController.text.trim(),
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      Navigator.of(context).pop(true);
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
    return AlertDialog(
      title: Text(l10n.addLedgerEntry),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _outletId,
                decoration: InputDecoration(
                  labelText: l10n.selectOutlet,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  for (final o in widget.outlets)
                    DropdownMenuItem<String>(
                      value: o.id,
                      child: Text(o.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _outletId = v);
                },
              ),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'income',
                    label: Text(l10n.entryTypeIncome),
                  ),
                  ButtonSegment(
                    value: 'expense',
                    label: Text(l10n.entryTypeExpense),
                  ),
                ],
                selected: <String>{_entryType},
                onSelectionChanged: (sel) =>
                    setState(() => _entryType = sel.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _categoryController,
                decoration: InputDecoration(
                  labelText: l10n.categoryLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.amountLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: l10n.descriptionLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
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
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
