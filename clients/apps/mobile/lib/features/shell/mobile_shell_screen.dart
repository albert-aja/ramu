import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_language_button.dart';
import '../auth/customer_auth_sheet.dart';
import '../menu/mobile_menu_tab.dart';
import '../mobile_providers.dart';
import '../orders/mobile_orders_tab.dart';
import '../promos/mobile_promos_tab.dart';
import '../reservations/mobile_reservations_tab.dart';
import '../rewards/mobile_rewards_tab.dart';

class MobileShellScreen extends ConsumerStatefulWidget {
  const MobileShellScreen({super.key});

  @override
  ConsumerState<MobileShellScreen> createState() => _MobileShellScreenState();
}

class _MobileShellScreenState extends ConsumerState<MobileShellScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final outletsAsync = ref.watch(mobileOutletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitleMobile),
        actions: [
          const MobileLanguageButton(),
          if (auth.isAuthenticated)
            IconButton(
              tooltip: l10n.signOut,
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout),
            )
          else
            IconButton(
              tooltip: l10n.signIn,
              onPressed: () => showCustomerAuthSheet(context),
              icon: const Icon(Icons.person_outline),
            ),
        ],
      ),
      body: outletsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.apiOffline(e.toString())),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.invalidate(mobileOutletsProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (outlets) {
          if (outlets.isEmpty) {
            return Center(child: Text(l10n.noOutletsAvailable));
          }
          final selectedId = ref.watch(mobileSelectedOutletIdProvider);
          final outlet = selectedId == null
              ? outlets.first
              : outlets.firstWhere(
                  (o) => o.id == selectedId,
                  orElse: () => outlets.first,
                );

          return switch (_index) {
            0 => MobileMenuTab(outlets: outlets, selectedOutlet: outlet),
            1 => MobilePromosTab(outletId: outlet.id),
            2 => const MobileRewardsTab(),
            3 => const MobileOrdersTab(),
            _ => MobileReservationsTab(outlet: outlet),
          };
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (idx) => setState(() => _index = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.coffee_outlined),
            selectedIcon: const Icon(Icons.coffee),
            label: l10n.navMenu,
          ),
          NavigationDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign),
            label: l10n.navPromos,
          ),
          NavigationDestination(
            icon: const Icon(Icons.card_giftcard_outlined),
            selectedIcon: const Icon(Icons.card_giftcard),
            label: l10n.navRewards,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.navOrders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_seat_outlined),
            selectedIcon: const Icon(Icons.event_seat),
            label: l10n.navReserve,
          ),
        ],
      ),
    );
  }
}
