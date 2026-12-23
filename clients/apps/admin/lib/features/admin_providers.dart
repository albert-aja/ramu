import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../shared/admin_l10n_helpers.dart';

final adminOutletsProvider = FutureProvider<List<OutletDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchAdminOutlets();
});

/// Null represents "All Outlets" (for HQ owners on P&L / ledger / audit / HR).
final adminSelectedOutletIdProvider = StateProvider<String?>((ref) => null);

class AdminDateRange {
  const AdminDateRange({required this.fromDate, required this.toDate});

  final DateTime fromDate;
  final DateTime toDate;

  String get fromIso => fmtDate(fromDate);
  String get toIso => fmtDate(toDate);
}

final adminPnlRangeProvider = StateProvider<AdminDateRange>((ref) {
  final now = DateTime.now();
  return AdminDateRange(
    fromDate: DateTime(now.year, now.month, 1),
    toDate: DateTime(now.year, now.month, now.day),
  );
});

final adminPnlProvider = FutureProvider<PnlSummaryDto>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  final range = ref.watch(adminPnlRangeProvider);
  return ref.watch(ramuApiClientProvider).fetchPnlSummary(
        outletId: outletId,
        fromDate: range.fromIso,
        toDate: range.toIso,
      );
});

final adminPerformanceProvider = FutureProvider<PerformanceDto>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  final range = ref.watch(adminPnlRangeProvider);
  return ref.watch(ramuApiClientProvider).fetchPerformance(
        outletId: outletId,
        fromDate: range.fromIso,
        toDate: range.toIso,
      );
});

final adminFinanceLedgerProvider =
    FutureProvider<List<FinanceLedgerEntryDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  final range = ref.watch(adminPnlRangeProvider);
  return ref.watch(ramuApiClientProvider).fetchFinanceLedger(
        outletId: outletId,
        fromDate: range.fromIso,
        toDate: range.toIso,
      );
});

final adminInventoryItemsProvider =
    FutureProvider<List<InventoryItemDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchAdminInventoryItems();
});

final adminOutletStockProvider =
    FutureProvider.family<List<OutletStockDto>, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletInventory(outletId);
});

final adminRecipesProvider =
    FutureProvider.family<List<RecipeItemDto>, String?>((ref, menuItemId) async {
  return ref.watch(ramuApiClientProvider).fetchRecipes(menuItemId: menuItemId);
});

final adminSuppliersProvider = FutureProvider<List<SupplierDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchSuppliers();
});

final adminPurchaseOrdersProvider =
    FutureProvider<List<PurchaseOrderDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  return ref.watch(ramuApiClientProvider).fetchPurchaseOrders(outletId: outletId);
});

final adminStockTransfersProvider =
    FutureProvider<List<StockTransferDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  return ref.watch(ramuApiClientProvider).fetchStockTransfers(outletId: outletId);
});

final adminOutletMenuProvider =
    FutureProvider.family<OutletMenuDto, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletMenu(outletId);
});

final adminStaffProvider = FutureProvider<List<StaffProfileDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  return ref.watch(ramuApiClientProvider).fetchStaff(outletId: outletId);
});

final adminShiftsProvider = FutureProvider<List<StaffShiftDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  return ref.watch(ramuApiClientProvider).fetchShifts(outletId: outletId);
});

final adminPromosProvider = FutureProvider<List<PromoDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchAdminPromos();
});

final adminRewardsProvider = FutureProvider<List<RewardDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchAdminRewards();
});

class AuditFilter {
  const AuditFilter({this.action = '', this.entityType = ''});

  final String action;
  final String entityType;
}

final adminAuditFilterProvider =
    StateProvider<AuditFilter>((ref) => const AuditFilter());

final adminAuditLogsProvider = FutureProvider<List<AuditLogDto>>((ref) async {
  final outletId = ref.watch(adminSelectedOutletIdProvider);
  final filter = ref.watch(adminAuditFilterProvider);
  return ref.watch(ramuApiClientProvider).fetchAuditLogs(
        outletId: outletId,
        action: filter.action,
        entityType: filter.entityType,
      );
});
