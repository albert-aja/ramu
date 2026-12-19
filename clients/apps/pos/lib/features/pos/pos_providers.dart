import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

final outletsProvider = FutureProvider<List<OutletDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchOutlets();
});

final selectedOutletIdProvider = StateProvider<String?>((ref) => null);

final selectedOutletProvider = Provider<OutletDto?>((ref) {
  final selectedId = ref.watch(selectedOutletIdProvider);
  final outlets = ref.watch(outletsProvider).valueOrNull ?? const <OutletDto>[];
  if (outlets.isEmpty) {
    return null;
  }
  if (selectedId == null) {
    return outlets.first;
  }
  for (final outlet in outlets) {
    if (outlet.id == selectedId) {
      return outlet;
    }
  }
  return outlets.first;
});

final outletMenuProvider =
    FutureProvider.family<OutletMenuDto, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletMenu(outletId);
});

final outletTablesProvider =
    FutureProvider.family<List<DiningTableDto>, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).fetchOutletTables(outletId);
});

final openOrdersFilterProvider = StateProvider<OrderStatus?>((ref) => null);

final posOrdersProvider =
    FutureProvider.family<List<OrderDto>, String>((ref, outletId) async {
  final filter = ref.watch(openOrdersFilterProvider);
  return ref.watch(ramuApiClientProvider).fetchPosOrders(
        outletId,
        status: filter,
      );
});

final activeCashSessionProvider =
    FutureProvider.family<CashSessionDto?, String>((ref, outletId) async {
  return ref.watch(ramuApiClientProvider).getActiveCashSession(outletId);
});

final posInventoryItemsProvider =
    FutureProvider<List<InventoryItemDto>>((ref) async {
  return ref.watch(ramuApiClientProvider).fetchPosInventoryItems();
});

class CartLine {
  const CartLine({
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

  CartLine copyWith({int? qty}) => CartLine(
        menuItem: menuItem,
        qty: qty ?? this.qty,
        modifiers: modifiers,
        notes: notes,
      );
}

class CartState {
  const CartState({
    this.lines = const <CartLine>[],
    this.fulfillmentType = FulfillmentType.dineIn,
    this.diningTableId,
    this.couponCode = '',
    this.orderNotes = '',
  });

  final List<CartLine> lines;
  final FulfillmentType fulfillmentType;
  final String? diningTableId;
  final String couponCode;
  final String orderNotes;

  int get totalItems => lines.fold<int>(0, (acc, l) => acc + l.qty);

  double get estimatedSubtotal =>
      lines.fold<double>(0, (acc, l) => acc + l.estimatedLineTotal);

  CartState copyWith({
    List<CartLine>? lines,
    FulfillmentType? fulfillmentType,
    String? diningTableId,
    bool clearDiningTable = false,
    String? couponCode,
    String? orderNotes,
  }) {
    return CartState(
      lines: lines ?? this.lines,
      fulfillmentType: fulfillmentType ?? this.fulfillmentType,
      diningTableId:
          clearDiningTable ? null : (diningTableId ?? this.diningTableId),
      couponCode: couponCode ?? this.couponCode,
      orderNotes: orderNotes ?? this.orderNotes,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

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
      final updated = List<CartLine>.of(state.lines);
      updated[idx] = updated[idx].copyWith(qty: updated[idx].qty + qty);
      state = state.copyWith(lines: updated);
    } else {
      state = state.copyWith(
        lines: <CartLine>[
          ...state.lines,
          CartLine(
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
    final updated = List<CartLine>.of(state.lines);
    updated[index] = updated[index].copyWith(qty: updated[index].qty + 1);
    state = state.copyWith(lines: updated);
  }

  void decrementQty(int index) {
    final updated = List<CartLine>.of(state.lines);
    if (updated[index].qty <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(qty: updated[index].qty - 1);
    }
    state = state.copyWith(lines: updated);
  }

  void removeAt(int index) {
    final updated = List<CartLine>.of(state.lines)..removeAt(index);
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

  void setCouponCode(String value) {
    state = state.copyWith(couponCode: value);
  }

  void setOrderNotes(String value) {
    state = state.copyWith(orderNotes: value);
  }

  void clear() {
    state = const CartState();
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(CartNotifier.new);
