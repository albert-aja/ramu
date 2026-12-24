import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../admin_providers.dart';

class AdminPerformanceTab extends ConsumerWidget {
  const AdminPerformanceTab({required this.currency, super.key});

  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    return ref
        .watch(adminPerformanceProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
          data: (data) {
            if (data.hourly.isEmpty && data.staff.isEmpty) {
              return RamuMascotEmptyState(
                pose: RamuMascotPose.managerFinance,
                message: l10n.perfEmpty,
                mascotSize: 92,
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.hourly.isNotEmpty)
                    _Section(
                      children: [
                        Text(l10n.perfHeatmapTitle, style: titleStyle),
                        const SizedBox(height: 8),
                        _Heatmap(cells: data.hourly, currency: currency),
                      ],
                    ),
                  if (data.topItems.isNotEmpty)
                    _Section(
                      children: [
                        Text(l10n.perfTopItemsTitle, style: titleStyle),
                        Text(
                          l10n.perfTopItemsHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        _TopItems(items: data.topItems, currency: currency),
                      ],
                    ),
                  if (data.staff.isNotEmpty)
                    _Section(
                      children: [
                        Text(l10n.perfStaffTitle, style: titleStyle),
                        _StaffTable(rows: data.staff, currency: currency),
                      ],
                    ),
                ],
              ),
            );
          },
        );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// Weekday rows by hour columns; one hue, darker means more sales.
class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.cells, required this.currency});

  static const double _cell = 36;
  static const double _labelWidth = 40;

  final List<HourlySalesDto> cells;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.labelSmall;
    final days = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    final hours = cells.map((c) => c.hour);
    final first = hours.reduce((a, b) => a < b ? a : b);
    final last = hours.reduce((a, b) => a > b ? a : b);
    final max = cells.fold<double>(
      1,
      (acc, c) => c.salesAmount > acc ? c.salesAmount : acc,
    );
    final byKey = {for (final c in cells) (c.dayOfWeek, c.hour): c};
    Color shade(double share) => Color.alphaBlend(
      scheme.primary.withValues(alpha: share),
      scheme.surfaceContainerHighest,
    );

    Widget square(Color color) => Container(
      width: _cell - 2,
      height: _cell - 2,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: _labelWidth),
                  for (var h = first; h <= last; h++)
                    SizedBox(
                      width: _cell,
                      child: Text(
                        '$h',
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                    ),
                ],
              ),
              for (var day = 1; day <= 7; day++)
                Row(
                  children: [
                    SizedBox(
                      width: _labelWidth,
                      child: Text(days[day - 1], style: small),
                    ),
                    for (var h = first; h <= last; h++)
                      if (byKey[(day, h)] case final c?)
                        Tooltip(
                          key: ValueKey('heat-$day-$h'),
                          message: l10n.perfCellTooltip(
                            days[day - 1],
                            h.toString().padLeft(2, '0'),
                            CurrencyFormatter.formatMoney(
                              c.salesAmount,
                              currency,
                            ),
                            c.orderCount,
                          ),
                          child: square(
                            shade(0.25 + 0.75 * c.salesAmount / max),
                          ),
                        )
                      else
                        square(shade(0)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(l10n.perfLow, style: small),
            const SizedBox(width: 4),
            for (final share in const [0.25, 0.5, 0.75, 1.0])
              square(shade(share)),
            const SizedBox(width: 4),
            Text(l10n.perfHigh, style: small),
          ],
        ),
      ],
    );
  }
}

class _TopItems extends StatelessWidget {
  const _TopItems({required this.items, required this.currency});

  final List<TopItemDto> items;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final max = items.fold<int>(
      1,
      (acc, i) => i.qtySold > acc ? i.qtySold : acc,
    );
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 160,
                  child: Text(item.itemName, overflow: TextOverflow.ellipsis),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: item.qtySold / max,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${l10n.perfQtySold(item.qtySold)} · '
                  '${CurrencyFormatter.formatMoney(item.salesAmount, currency)}',
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StaffTable extends StatelessWidget {
  const _StaffTable({required this.rows, required this.currency});

  final List<StaffPerformanceDto> rows;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    String money(double v) => CurrencyFormatter.formatMoney(v, currency);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          DataColumn(label: Text(l10n.perfStaffColumn)),
          DataColumn(label: Text(l10n.perfOrdersColumn), numeric: true),
          DataColumn(label: Text(l10n.perfSalesColumn), numeric: true),
          DataColumn(label: Text(l10n.perfHoursColumn), numeric: true),
          DataColumn(label: Text(l10n.perfPerHourColumn), numeric: true),
        ],
        rows: [
          for (final r in rows)
            DataRow(
              cells: [
                DataCell(Text(r.fullName)),
                DataCell(Text('${r.orderCount}')),
                DataCell(Text(money(r.salesAmount))),
                DataCell(Text(r.hoursWorked.toStringAsFixed(1))),
                // Without clocked hours there is no rate to show.
                DataCell(Text(r.hoursWorked > 0 ? money(r.salesPerHour) : '—')),
              ],
            ),
        ],
      ),
    );
  }
}
