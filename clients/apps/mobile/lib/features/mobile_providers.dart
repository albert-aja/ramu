import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

final mobileOutletsProvider = FutureProvider<List<OutletDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchOutlets();
});

final mobileSelectedOutletIdProvider = StateProvider<String?>((ref) => null);

final activeTableQrProvider = StateProvider<TableQrContextDto?>((ref) => null);

final mobileOutletMenuProvider =
    FutureProvider.family<OutletMenuDto, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletMenu(outletId);
});

final mobileOutletTablesProvider =
    FutureProvider.family<List<DiningTableDto>, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletTables(outletId);
});

final mobilePromosProvider =
    FutureProvider.family<List<PromoDto>, String?>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchPromos(outletId: outletId);
});

final mobilePublicRewardsProvider =
    FutureProvider<List<RewardDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchPublicRewards();
});

final customerLoyaltyProvider = FutureProvider<CustomerLoyaltyDto>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchCustomerLoyalty();
});

final customerOrdersProvider = FutureProvider<List<OrderDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchCustomerOrders();
});

final customerReservationsProvider =
    FutureProvider<List<ReservationDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchCustomerReservations();
});

final customerOrderRealtimeProvider =
    Provider<CustomerOrderRealtimeService>((ref) {
  final service = CustomerOrderRealtimeService();
  ref.onDispose(service.dispose);
  return service;
});

class MobileCartLine {
  const MobileCartLine({
    required this.menuItem,
    required this.qty,
    required this.modifiers,
    this.notes,
  });

  final MenuItemDto menuItem;
  final int qty;
  final List<ModifierOptionDto> modifiers;
  final String? notes;

  double get modifierSum =>
      modifiers.fold<double>(0, (acc, m) => acc + m.priceDelta);

  double get estimatedLineTotal =>
      (menuItem.effectivePrice + modifierSum) * qty;

  MobileCartLine copyWith({int? qty}) => MobileCartLine(
        menuItem: menuItem,
        qty: qty ?? this.qty,
        modifiers: modifiers,
        notes: notes,
      );
}

class MobileCartState {
  const MobileCartState({
    this.lines = const <MobileCartLine>[],
    this.fulfillmentType = FulfillmentType.pickup,
    this.diningTableId,
    this.couponCode = '',
    this.orderNotes = '',
  });

  final List<MobileCartLine> lines;
  final FulfillmentType fulfillmentType;
  final String? diningTableId;
  final String couponCode;
  final String orderNotes;

  int get totalItems => lines.fold<int>(0, (acc, l) => acc + l.qty);

  double get estimatedSubtotal =>
      lines.fold<double>(0, (acc, l) => acc + l.estimatedLineTotal);

  MobileCartState copyWith({
    List<MobileCartLine>? lines,
    FulfillmentType? fulfillmentType,
    String? diningTableId,
    bool clearDiningTable = false,
    String? couponCode,
    String? orderNotes,
  }) {
    return MobileCartState(
      lines: lines ?? this.lines,
      fulfillmentType: fulfillmentType ?? this.fulfillmentType,
      diningTableId:
          clearDiningTable ? null : (diningTableId ?? this.diningTableId),
      couponCode: couponCode ?? this.couponCode,
      orderNotes: orderNotes ?? this.orderNotes,
    );
  }
}

class MobileCartNotifier extends Notifier<MobileCartState> {
  @override
  MobileCartState build() => const MobileCartState();

  void addItem({
    required MenuItemDto menuItem,
    required int qty,
    required List<ModifierOptionDto> modifiers,
    String? notes,
  }) {
    final normalizedMods = modifiers.map((m) => m.id).toList()..sort();
    final modKey = normalizedMods.join(',');
    final noteKey = (notes ?? '').trim();

    final idx = state.lines.indexWhere((line) {
      final lineMods = line.modifiers.map((m) => m.id).toList()..sort();
      return line.menuItem.id == menuItem.id &&
          lineMods.join(',') == modKey &&
          (line.notes ?? '').trim() == noteKey;
    });

    if (idx >= 0) {
      final updated = List<MobileCartLine>.of(state.lines);
      updated[idx] = updated[idx].copyWith(qty: updated[idx].qty + qty);
      state = state.copyWith(lines: updated);
    } else {
      state = state.copyWith(
        lines: <MobileCartLine>[
          ...state.lines,
          MobileCartLine(
            menuItem: menuItem,
            qty: qty,
            modifiers: modifiers,
            notes: noteKey.isEmpty ? null : noteKey,
          ),
        ],
      );
    }
  }

  void incrementQty(int index) {
    final updated = List<MobileCartLine>.of(state.lines);
    updated[index] = updated[index].copyWith(qty: updated[index].qty + 1);
    state = state.copyWith(lines: updated);
  }

  void decrementQty(int index) {
    final updated = List<MobileCartLine>.of(state.lines);
    if (updated[index].qty <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(qty: updated[index].qty - 1);
    }
    state = state.copyWith(lines: updated);
  }

  void setFulfillmentType(FulfillmentType type) {
    state = state.copyWith(
      fulfillmentType: type,
      clearDiningTable: type == FulfillmentType.pickup,
    );
  }

  void setDiningTable(String? tableId) {
    state = state.copyWith(
      diningTableId: tableId,
      clearDiningTable: tableId == null,
    );
  }

  void setCouponCode(String code) {
    state = state.copyWith(couponCode: code);
  }

  void setOrderNotes(String value) {
    state = state.copyWith(orderNotes: value);
  }

  void clear() {
    state = const MobileCartState();
  }
}

final mobileCartProvider =
    NotifierProvider<MobileCartNotifier, MobileCartState>(
  MobileCartNotifier.new,
);
