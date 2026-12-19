import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/l10n_helpers.dart';
import '../../shared/language_toggle_button.dart';
import '../kds/kds_board_view.dart';
import '../pickup_board/pickup_board_screen.dart';
import '../pos/dialogs/cash_drawer_dialog.dart';
import '../pos/dialogs/waste_log_dialog.dart';
import '../pos/open_orders_view.dart';
import '../pos/pos_providers.dart';
import '../pos/pos_register_view.dart';

enum _ShellTab { pos, openOrders, kds }

class PosShellScreen extends ConsumerStatefulWidget {
  const PosShellScreen({super.key});

  @override
  ConsumerState<PosShellScreen> createState() => _PosShellScreenState();
}

class _PosShellScreenState extends ConsumerState<PosShellScreen> {
  _ShellTab? _activeTab;

  _ShellTab _initialTabForRole(StaffRole role) => switch (role) {
        StaffRole.barista || StaffRole.kitchen => _ShellTab.kds,
        _ => _ShellTab.pos,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final staff = auth.profile?.staff;

    if (staff == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitlePos),
          actions: [
            const LanguageToggleButton(),
            IconButton(
              tooltip: l10n.signOut,
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: Center(child: Text(l10n.staffOnlyWarning)),
      );
    }

    final activeTab = _activeTab ?? _initialTabForRole(staff.role);
    final outletsAsync = ref.watch(outletsProvider);

    return outletsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitlePos)),
        body: Center(child: Text(l10n.errorGeneric(e.toString()))),
      ),
      data: (outlets) {
        if (outlets.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appTitlePos)),
            body: Center(child: Text(l10n.noOutletsAvailable)),
          );
        }
        final selectedOutletId = ref.watch(selectedOutletIdProvider) ??
            staff.outletId ??
            outlets.first.id;
        final outlet = outlets.firstWhere(
          (o) => o.id == selectedOutletId,
          orElse: () => outlets.first,
        );
        final activeSession =
            ref.watch(activeCashSessionProvider(outlet.id)).valueOrNull;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    l10n.appTitlePos,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                if (staff.outletId == null)
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: outlet.id,
                      items: outlets
                          .map(
                            (o) => DropdownMenuItem<String>(
                              value: o.id,
                              child: Text(o.code),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(selectedOutletIdProvider.notifier).state =
                              val;
                        }
                      },
                    ),
                  )
                else
                  Chip(label: Text(outlet.code)),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => CashDrawerDialog(
                      outletId: outlet.id,
                      currencyCode: outlet.currencyCode,
                      activeSession: activeSession,
                    ),
                  );
                },
                icon: Icon(
                  activeSession != null ? Icons.lock_open : Icons.lock_outline,
                  size: 18,
                ),
                label: Text(
                  activeSession != null
                      ? l10n.cashDrawerOpenBadge
                      : l10n.cashDrawerClosedBadge,
                ),
              ),
              IconButton(
                tooltip: l10n.pickupBoardLaunchAction,
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PickupBoardScreen(initialOutletId: outlet.id),
                    ),
                  );
                },
                icon: const Icon(Icons.tv, size: 20),
              ),
              TextButton.icon(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => WasteLogDialog(outletId: outlet.id),
                  );
                },
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: Text(l10n.logWasteAction),
              ),
              const LanguageToggleButton(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    '${staff.fullName} (${l10n.staffRoleLabel(staff.role)})',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.signOut,
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
                icon: const Icon(Icons.logout),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<_ShellTab>(
                    segments: [
                      ButtonSegment(
                        value: _ShellTab.pos,
                        icon: const Icon(Icons.point_of_sale, size: 18),
                        label: Text(l10n.tabPos),
                      ),
                      ButtonSegment(
                        value: _ShellTab.openOrders,
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: Text(l10n.tabOpenOrders),
                      ),
                      ButtonSegment(
                        value: _ShellTab.kds,
                        icon: const Icon(Icons.kitchen, size: 18),
                        label: Text(l10n.tabKds),
                      ),
                    ],
                    selected: <_ShellTab>{activeTab},
                    onSelectionChanged: (sel) =>
                        setState(() => _activeTab = sel.first),
                  ),
                ),
              ),
            ),
          ),
          body: switch (activeTab) {
            _ShellTab.pos => PosRegisterView(
                outletId: outlet.id,
                currencyCode: outlet.currencyCode,
              ),
            _ShellTab.openOrders => OpenOrdersView(
                outletId: outlet.id,
                currencyCode: outlet.currencyCode,
              ),
            _ShellTab.kds => KdsBoardView(outletId: outlet.id),
          },
        );
      },
    );
  }
}
