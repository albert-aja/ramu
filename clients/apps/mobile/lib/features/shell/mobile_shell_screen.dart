import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_language_button.dart';
import '../auth/customer_auth_sheet.dart';
import '../menu/mobile_menu_tab.dart';
import '../menu/table_qr_dialog.dart';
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
  void initState() {
    super.initState();
    const initialToken = String.fromEnvironment('TABLE_QR_TOKEN');
    if (initialToken.isNotEmpty) {
      unawaited(_bootstrapTableQr(initialToken));
    }
  }

  Future<void> _bootstrapTableQr(String token) async {
    try {
      final ctx = await ref.read(ramuApiClientProvider).resolveTableQr(token);
      if (mounted) {
        _applyTableQr(ctx);
      }
    } catch (_) {
      // Ignore invalid startup token so guest can still browse normally.
    }
  }

  void _applyTableQr(TableQrContextDto ctx) {
    ref.read(activeTableQrProvider.notifier).state = ctx;
    ref.read(mobileSelectedOutletIdProvider.notifier).state = ctx.outlet.id;
    final cart = ref.read(mobileCartProvider.notifier);
    cart.clear();
    cart.setFulfillmentType(FulfillmentType.dineIn);
    cart.setDiningTable(ctx.table.id);
    setState(() => _index = 0);
  }

  Future<void> _openTableQrDialog() async {
    final ctx = await showDialog<TableQrContextDto>(
      context: context,
      builder: (_) => const TableQrDialog(),
    );
    if (ctx != null && mounted) {
      _applyTableQr(ctx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final outletsAsync = ref.watch(mobileOutletsProvider);
    final tableQr = ref.watch(activeTableQrProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitleMobile),
        actions: [
          IconButton(
            tooltip: l10n.tableQrAction,
            onPressed: _openTableQrDialog,
            icon: const Icon(Icons.qr_code_scanner),
          ),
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
          final outlet = tableQr != null
              ? tableQr.outlet
              : (selectedId == null
                    ? outlets.first
                    : outlets.firstWhere(
                        (o) => o.id == selectedId,
                        orElse: () => outlets.first,
                      ));

          return switch (_index) {
            0 => MobileMenuTab(
              outlets: outlets,
              selectedOutlet: outlet,
              onOpenPromos: () => setState(() => _index = 1),
              onOpenRewards: () => setState(() => _index = 2),
            ),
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
