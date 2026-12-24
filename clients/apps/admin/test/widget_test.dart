import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_admin/main.dart';
import 'package:ramu_core/ramu_core.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initial);

  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;
}

class _FakeAdminApiClient extends RamuApiClient {
  _FakeAdminApiClient()
      : super(
          env: const RamuEnv(
            apiBaseUrl: 'http://test/api/v1',
            supabaseUrl: '',
            supabaseAnonKey: '',
          ),
        );

  bool ledgerAdded = false;
  bool stockAdjusted = false;
  bool? toggledAvailability;
  String? clockedInShiftId;

  @override
  Future<HealthResponse> checkHealth() async => HealthResponse(
        status: 'UP',
        service: 'ramu-api',
        timestamp: DateTime.utc(2026, 12, 19),
      );

  @override
  Future<List<OutletDto>> fetchAdminOutlets() async => const <OutletDto>[
        OutletDto(
          id: 'out-1',
          code: 'JKT-SCBD',
          name: 'Ramu SCBD Flagship',
          timezone: 'Asia/Jakarta',
          currencyCode: 'IDR',
          taxRate: 0.11,
          loyaltyEarnDivisor: 10000,
          isActive: true,
        ),
        OutletDto(
          id: 'out-2',
          code: 'JKT-KMG',
          name: 'Ramu Kemang Roastery',
          timezone: 'Asia/Jakarta',
          currencyCode: 'IDR',
          taxRate: 0.11,
          loyaltyEarnDivisor: 10000,
          isActive: true,
        ),
      ];

  @override
  Future<PerformanceDto> fetchPerformance({
    String? outletId,
    required String fromDate,
    required String toDate,
  }) async {
    return const PerformanceDto(
      hourly: <HourlySalesDto>[
        HourlySalesDto(
          dayOfWeek: 1,
          hour: 9,
          orderCount: 2,
          salesAmount: 70000,
        ),
      ],
      topItems: <TopItemDto>[
        TopItemDto(
          menuItemId: 'm1',
          itemName: 'Latte',
          qtySold: 3,
          salesAmount: 60000,
        ),
      ],
      staff: <StaffPerformanceDto>[
        StaffPerformanceDto(
          staffId: 's1',
          fullName: 'Cici Cashier',
          orderCount: 2,
          salesAmount: 70000,
          hoursWorked: 4,
          salesPerHour: 17500,
        ),
      ],
    );
  }

  @override
  Future<PnlSummaryDto> fetchPnlSummary({
    String? outletId,
    required String fromDate,
    required String toDate,
  }) async =>
      const PnlSummaryDto(
        fromDate: '2026-12-01',
        toDate: '2026-12-19',
        totalIncome: 500000,
        totalExpense: 150000,
        netProfit: 350000,
        breakdown: <PnlCategoryRowDto>[
          PnlCategoryRowDto(
            entryType: 'income',
            category: 'sales',
            totalAmount: 500000,
          ),
          PnlCategoryRowDto(
            entryType: 'expense',
            category: 'waste',
            totalAmount: 150000,
          ),
        ],
      );

  @override
  Future<List<FinanceLedgerEntryDto>> fetchFinanceLedger({
    String? outletId,
    String? entryType,
    String? fromDate,
    String? toDate,
    int page = 1,
    int size = 30,
  }) async =>
      <FinanceLedgerEntryDto>[
        FinanceLedgerEntryDto(
          id: 'fl-1',
          outletId: 'out-1',
          entryType: 'income',
          category: 'sales',
          amount: 500000,
          currencyCode: 'IDR',
          entryDate: '2026-12-19',
          description: 'Daily sales',
          createdAt: DateTime.utc(2026, 12, 19),
        ),
      ];

  @override
  Future<FinanceLedgerEntryDto> createFinanceLedgerEntry({
    required String outletId,
    required String entryType,
    required String category,
    required double amount,
    String? currencyCode,
    String? entryDate,
    String? description,
  }) async {
    ledgerAdded = true;
    return FinanceLedgerEntryDto(
      id: 'fl-2',
      outletId: outletId,
      entryType: entryType,
      category: category,
      amount: amount,
      currencyCode: currencyCode ?? 'IDR',
      entryDate: entryDate ?? '2026-12-19',
      description: description,
      createdAt: DateTime.utc(2026, 12, 19),
    );
  }

  @override
  Future<List<InventoryItemDto>> fetchAdminInventoryItems() async =>
      const <InventoryItemDto>[
        InventoryItemDto(
          id: 'inv-1',
          sku: 'ING-BEANS',
          name: 'Espresso Beans',
          itemType: 'ingredient',
          unit: 'g',
          reorderPoint: 500,
          unitCost: 0.28,
          isActive: true,
        ),
      ];

  @override
  Future<List<OutletStockDto>> fetchOutletInventory(String outletId) async =>
      const <OutletStockDto>[
        OutletStockDto(
          inventoryItemId: 'inv-1',
          sku: 'ING-BEANS',
          name: 'Espresso Beans',
          itemType: 'ingredient',
          unit: 'g',
          qtyOnHand: -12,
          reorderPoint: 500,
          lowStock: true,
        ),
      ];

  @override
  Future<OutletStockDto> adjustInventory({
    required String outletId,
    required String inventoryItemId,
    required double qtyDelta,
    required String reason,
    required String managerPin,
  }) async {
    stockAdjusted = true;
    return const OutletStockDto(
      inventoryItemId: 'inv-1',
      sku: 'ING-BEANS',
      name: 'Espresso Beans',
      itemType: 'ingredient',
      unit: 'g',
      qtyOnHand: 488,
      reorderPoint: 500,
      lowStock: true,
    );
  }

  @override
  Future<OutletMenuDto> fetchOutletMenu(String outletId) async =>
      const OutletMenuDto(
        outletId: 'out-1',
        categories: <MenuCategoryDto>[
          MenuCategoryDto(
            id: 'cat-1',
            name: 'Coffee',
            station: PrepStation.bar,
            sortOrder: 1,
            items: <MenuItemDto>[
              MenuItemDto(
                id: 'item-1',
                sku: 'COF-1',
                name: 'Americano',
                basePrice: 30000,
                effectivePrice: 30000,
                isAvailable: true,
                modifiers: <ModifierOptionDto>[],
              ),
            ],
          ),
        ],
      );

  int? savedDailyCap;

  @override
  Future<void> setDailyCap({
    required String outletId,
    required String menuItemId,
    required int portionsLeft,
  }) async {
    savedDailyCap = portionsLeft;
  }

  @override
  Future<void> updateOutletMenuAvailability({
    required String outletId,
    required String menuItemId,
    required bool isAvailable,
    double? priceOverride,
  }) async {
    toggledAvailability = isAvailable;
  }

  @override
  Future<List<RecipeItemDto>> fetchRecipes({
    String? menuItemId,
    String? modifierOptionId,
  }) async =>
      const <RecipeItemDto>[];

  @override
  Future<List<SupplierDto>> fetchSuppliers() async => const <SupplierDto>[];

  @override
  Future<List<PurchaseOrderDto>> fetchPurchaseOrders({
    String? outletId,
  }) async =>
      const <PurchaseOrderDto>[];

  @override
  Future<List<StockTransferDto>> fetchStockTransfers({
    String? outletId,
  }) async =>
      const <StockTransferDto>[];

  @override
  Future<List<StaffProfileDto>> fetchStaff({String? outletId}) async =>
      const <StaffProfileDto>[
        StaffProfileDto(
          id: 'st-bar',
          outletId: 'out-1',
          fullName: 'Andi Wijaya',
          email: 'barista.scbd@ramu.cafe',
          role: StaffRole.barista,
          payType: 'hourly',
          payRate: 40000,
          hasPin: false,
          isActive: true,
        ),
      ];

  @override
  Future<List<StaffShiftDto>> fetchShifts({
    String? outletId,
    String? staffId,
  }) async =>
      <StaffShiftDto>[
        StaffShiftDto(
          id: 'sh-1',
          staffId: 'st-bar',
          outletId: 'out-1',
          scheduledStart: DateTime.utc(2026, 12, 19, 1),
          scheduledEnd: DateTime.utc(2026, 12, 19, 9),
          status: 'scheduled',
        ),
      ];

  @override
  Future<StaffShiftDto> clockInShift(String shiftId) async {
    clockedInShiftId = shiftId;
    return StaffShiftDto(
      id: shiftId,
      staffId: 'st-bar',
      outletId: 'out-1',
      scheduledStart: DateTime.utc(2026, 12, 19, 1),
      scheduledEnd: DateTime.utc(2026, 12, 19, 9),
      actualClockIn: DateTime.utc(2026, 12, 19, 1, 5),
      status: 'clocked_in',
    );
  }

  @override
  Future<List<PromoDto>> fetchAdminPromos() async => <PromoDto>[
        PromoDto(
          id: 'pr-1',
          title: 'Launch Promo',
          body: 'Global news',
          startsAt: DateTime.utc(2026, 12, 1),
          isActive: true,
        ),
      ];

  @override
  Future<List<RewardDto>> fetchAdminRewards() async => const <RewardDto>[
        RewardDto(
          id: 'rw-1',
          code: 'DISC10K',
          name: 'IDR 10k Off',
          rewardType: 'discount_coupon',
          pointsCost: 25,
          validDays: 30,
          isActive: true,
        ),
      ];

  @override
  Future<List<AuditLogDto>> fetchAuditLogs({
    String? outletId,
    String? entityType,
    String? action,
    int page = 1,
    int size = 30,
  }) async =>
      <AuditLogDto>[
        AuditLogDto(
          id: 'au-1',
          action: 'INVENTORY_MANUAL_ADJUST',
          entityType: 'outlet_inventory',
          payload: const <String, dynamic>{'reason': 'Stock count fix'},
          createdAt: DateTime.utc(2026, 12, 19, 10),
        ),
      ];
}

AuthSessionState _ownerSession() => const AuthSessionState(
      accessToken: 'fake-owner-jwt',
      profile: MeResponseDto(
        authUserId: 'auth-owner',
        actorType: 'staff',
        staff: StaffProfileDto(
          id: 'st-owner',
          outletId: null,
          fullName: 'Raka Pratama',
          email: 'owner@ramu.cafe',
          role: StaffRole.owner,
          payType: 'monthly',
          payRate: 25000000,
          hasPin: true,
          isActive: true,
        ),
      ),
    );

void main() {
  testWidgets('admin login renders EN copy and toggles to ID', (tester) async {
    final api = _FakeAdminApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ramuApiClientProvider.overrideWithValue(api)],
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ramu Back-Office'), findsWidgets);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(RamuMascot), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('finance performance tab shows heatmap, top items and staff',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(_FakeAdminApiClient()),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_ownerSession())),
        ],
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();

    expect(find.text('Sales by Day and Hour'), findsOneWidget);
    expect(find.byKey(const ValueKey('heat-1-9')), findsOneWidget);
    expect(find.text('Latte'), findsOneWidget);
    expect(find.textContaining('3 sold'), findsOneWidget);
    expect(find.text('Cici Cashier'), findsOneWidget);
    expect(find.text('Sales / Hour'), findsOneWidget);
  });

  testWidgets('finance P&L renders KPIs and adds manual ledger entry',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _FakeAdminApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_ownerSession())),
        ],
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Income'), findsOneWidget);
    expect(find.text('Total Expense'), findsOneWidget);
    expect(find.text('Net Profit'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    await tester.tap(find.text('Add Entry'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Amount'),
      '75000',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(api.ledgerAdded, isTrue);
    expect(find.text('Ledger entry recorded.'), findsOneWidget);
  });

  testWidgets('inventory shows low stock, adjusts with PIN, and menu toggles 86',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _FakeAdminApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_ownerSession())),
        ],
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Inventory
    await tester.tap(find.text('Inventory').first);
    await tester.pumpAndSettle();
    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Qty Delta (+/-)'),
      '500',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Reason'),
      'Delivery recount',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Manager Override PIN'),
      '123456',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(api.stockAdjusted, isTrue);

    // Switch to Menu & 86
    await tester.tap(find.text('Menu & 86').first);
    await tester.pumpAndSettle();
    expect(find.text('Americano'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(api.toggledAvailability, isFalse);

    await tester.tap(find.text('Daily cap'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(api.savedDailyCap, 12);
  });

  testWidgets('HR clock-in, promos/rewards, and audit logs render properly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _FakeAdminApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_ownerSession())),
        ],
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('HR & Shifts').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shifts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clock In'));
    await tester.pumpAndSettle();
    expect(api.clockedInShiftId, 'sh-1');

    await tester.tap(find.text('Promos').first);
    await tester.pumpAndSettle();
    expect(find.text('Launch Promo'), findsOneWidget);

    await tester.tap(find.text('Audit Logs').first);
    await tester.pumpAndSettle();
    expect(find.text('INVENTORY_MANUAL_ADJUST'), findsOneWidget);
    expect(find.textContaining('Stock count fix'), findsOneWidget);
  });
}
