import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/admin_l10n_helpers.dart';
import '../../shared/admin_language_button.dart';
import '../admin_providers.dart';
import '../audit/admin_audit_view.dart';
import '../finance/admin_finance_view.dart';
import '../hr/admin_hr_view.dart';
import '../inventory/admin_inventory_view.dart';
import '../menu/admin_menu_view.dart';
import '../promos/admin_promos_rewards_view.dart';

class AdminShellScreen extends ConsumerStatefulWidget {
  const AdminShellScreen({super.key});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final staff = auth.profile?.staff;
    final isAllowed =
        staff != null &&
        (staff.role == StaffRole.owner || staff.role == StaffRole.manager);

    if (!isAllowed) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitleAdmin),
          actions: [
            const AdminLanguageButton(),
            IconButton(
              tooltip: l10n.signOut,
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: Center(child: Text(l10n.adminOnlyWarning)),
      );
    }

    final outletsAsync = ref.watch(adminOutletsProvider);
    return outletsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitleAdmin)),
        body: Center(child: Text(l10n.errorGeneric(e.toString()))),
      ),
      data: (outlets) {
        if (outlets.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appTitleAdmin)),
            body: Center(child: Text(l10n.noOutletsAvailable)),
          );
        }
        final selectedId = ref.watch(adminSelectedOutletIdProvider);
        final scopedOutlet = selectedId == null
            ? (staff.outletId != null
                  ? outlets.firstWhere(
                      (o) => o.id == staff.outletId,
                      orElse: () => outlets.first,
                    )
                  : outlets.first)
            : outlets.firstWhere(
                (o) => o.id == selectedId,
                orElse: () => outlets.first,
              );

        final destinations = <NavigationRailDestination>[
          NavigationRailDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: Text(l10n.adminNavFinance),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: Text(l10n.adminNavInventory),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.restaurant_menu_outlined),
            selectedIcon: const Icon(Icons.restaurant_menu),
            label: Text(l10n.adminNavMenu),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.badge_outlined),
            selectedIcon: const Icon(Icons.badge),
            label: Text(l10n.adminNavHr),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign),
            label: Text(l10n.adminNavPromos),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: Text(l10n.adminNavAudit),
          ),
        ];

        final content = switch (_selectedIndex) {
          0 => AdminFinanceView(outlets: outlets, defaultOutlet: scopedOutlet),
          1 => AdminInventoryView(outlets: outlets, activeOutlet: scopedOutlet),
          2 => AdminMenuView(outlet: scopedOutlet),
          3 => AdminHrView(outlets: outlets, defaultOutlet: scopedOutlet),
          4 => AdminPromosRewardsView(outlets: outlets),
          _ => const AdminAuditView(),
        };

        // Titled page with a readable width, so wide screens do not stretch rows.
        final page = Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Text(
                    (destinations[_selectedIndex].label as Text).data ?? '',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.appTitleAdmin),
                const SizedBox(width: 12),
                if (staff.role == StaffRole.owner)
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: selectedId,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.allOutlets),
                        ),
                        for (final o in outlets)
                          DropdownMenuItem<String?>(
                            value: o.id,
                            child: Text(o.code),
                          ),
                      ],
                      onChanged: (val) =>
                          ref
                                  .read(adminSelectedOutletIdProvider.notifier)
                                  .state =
                              val,
                    ),
                  )
                else
                  Chip(label: Text(scopedOutlet.code)),
              ],
            ),
            actions: [
              const AdminLanguageButton(),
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
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 840) {
                return Row(
                  children: [
                    NavigationRail(
                      extended: constraints.maxWidth >= 1150,
                      minExtendedWidth: 232,
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: RamuMascot(
                          pose: RamuMascotPose.managerFinance,
                          size: 48,
                          borderRadius: 14,
                        ),
                      ),
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (idx) =>
                          setState(() => _selectedIndex = idx),
                      destinations: destinations,
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: page),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(child: page),
                  NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (idx) =>
                        setState(() => _selectedIndex = idx),
                    destinations: [
                      for (final d in destinations)
                        NavigationDestination(
                          icon: d.icon,
                          selectedIcon: d.selectedIcon,
                          label: (d.label as Text).data ?? '',
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
