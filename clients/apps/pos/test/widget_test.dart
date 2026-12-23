import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';
import 'package:ramu_pos/features/kds/kds_providers.dart';
import 'package:ramu_pos/features/pickup_board/pickup_board_screen.dart';
import 'package:ramu_pos/main.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initial);

  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;
}

class _FakeRamuApiClient extends RamuApiClient {
  _FakeRamuApiClient()
      : super(
          env: const RamuEnv(
            apiBaseUrl: 'http://test/api/v1',
            supabaseUrl: '',
            supabaseAnonKey: '',
          ),
        );

  final List<String> advancedCalls = <String>[];
  List<PaymentLegPayload> capturedLegs = <PaymentLegPayload>[];
  CreateOrderPayload? lastCreatedOrder;

  static const OutletDto outlet = OutletDto(
    id: 'out-1',
    code: 'JKT-SCBD',
    name: 'Ramu SCBD Flagship',
    timezone: 'Asia/Jakarta',
    currencyCode: 'IDR',
    taxRate: 0.11,
    loyaltyEarnDivisor: 10000,
    isActive: true,
  );

  @override
  Future<HealthResponse> checkHealth() async => HealthResponse(
        status: 'UP',
        service: 'ramu-api',
        timestamp: DateTime.utc(2026, 12, 19),
      );

  @override
  Future<List<OutletDto>> fetchOutlets() async => const <OutletDto>[outlet];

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
                id: 'item-latte',
                sku: 'COF-LATTE',
                name: 'Iced Oat Latte',
                basePrice: 40000,
                effectivePrice: 40000,
                isAvailable: true,
                portionsLeft: 3,
                modifiers: <ModifierOptionDto>[],
              ),
              MenuItemDto(
                id: 'item-soldout',
                sku: 'PST-CAKE',
                name: 'Matcha Cake',
                basePrice: 35000,
                effectivePrice: 35000,
                isAvailable: false,
                modifiers: <ModifierOptionDto>[],
              ),
              MenuItemDto(
                id: 'item-capped',
                sku: 'KIT-SPECIAL',
                name: 'Daily Rendang',
                basePrice: 60000,
                effectivePrice: 60000,
                isAvailable: true,
                portionsLeft: 0,
                modifiers: <ModifierOptionDto>[],
              ),
            ],
          ),
        ],
      );

  @override
  Future<List<DiningTableDto>> fetchOutletTables(String outletId) async =>
      const <DiningTableDto>[
        DiningTableDto(
          id: 'tbl-1',
          outletId: 'out-1',
          tableCode: 'T01',
          capacity: 2,
          status: 'available',
          isActive: true,
        ),
      ];

  @override
  Future<CashSessionDto?> getActiveCashSession(String outletId) async => null;

  @override
  Future<List<OrderDto>> fetchPosOrders(
    String outletId, {
    OrderStatus? status,
  }) async =>
      const <OrderDto>[];

  @override
  Future<OrderDetailDto> createPosOrder(
    CreateOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    lastCreatedOrder = payload;
    return OrderDetailDto(
      order: OrderDto(
        id: 'ord-1',
        outletId: payload.outletId,
        ticketNumber: 1,
        displayCode: 'JKT-SCBD-001',
        channel: OrderChannel.pos,
        fulfillmentType: payload.fulfillmentType,
        status: OrderStatus.pendingPayment,
        currencyCode: 'IDR',
        subtotalAmount: 40000,
        discountAmount: 0,
        taxRate: 0.11,
        taxAmount: 4400,
        totalAmount: 44400,
        pointsEarned: 0,
        createdAt: DateTime.utc(2026, 12, 19),
      ),
      items: const <OrderItemDetailDto>[],
    );
  }

  @override
  Future<PaymentCaptureResultDto> capturePayment({
    required String orderId,
    required String idempotencyKey,
    required List<PaymentLegPayload> payments,
    String? cashSessionId,
  }) async {
    capturedLegs = payments;
    return const PaymentCaptureResultDto(
      orderId: 'ord-1',
      displayCode: 'JKT-SCBD-001',
      orderStatus: OrderStatus.queued,
      totalPaid: 44400,
      pointsEarned: 4,
      payments: <PaymentDto>[],
      lowStockAlerts: <LowStockAlertDto>[
        LowStockAlertDto(
          inventoryItemId: 'inv-1',
          sku: 'ING-BEANS',
          name: 'Espresso Beans',
          qtyAfter: -5,
          reorderPoint: 100,
        ),
      ],
    );
  }

  @override
  Future<List<KdsTicketDto>> fetchKdsQueue(
    String outletId, {
    PrepStation? station,
  }) async {
    final all = <KdsItemDto>[
      const KdsItemDto(
        id: 'oi-bar',
        itemName: 'Americano',
        station: PrepStation.bar,
        kdsStatus: KdsStatus.queued,
        qty: 1,
        modifiers: <String>['Less Sweet'],
      ),
      const KdsItemDto(
        id: 'oi-kit',
        itemName: 'Butter Croissant',
        station: PrepStation.kitchen,
        kdsStatus: KdsStatus.preparing,
        qty: 1,
        modifiers: <String>[],
      ),
    ];
    final filtered = station == null
        ? all
        : all.where((e) => e.station == station).toList();
    if (filtered.isEmpty) return const <KdsTicketDto>[];
    return <KdsTicketDto>[
      KdsTicketDto(
        orderId: 'ord-kds',
        displayCode: 'JKT-SCBD-009',
        fulfillmentType: FulfillmentType.pickup,
        orderStatus: OrderStatus.preparing,
        paidAt: DateTime.now().subtract(const Duration(minutes: 3)),
        items: filtered,
      ),
    ];
  }

  @override
  Future<KdsStatusUpdateDto> advanceKdsItemStatus(
    String orderItemId,
    KdsStatus targetStatus,
  ) async {
    advancedCalls.add('$orderItemId->${targetStatus.wireValue}');
    return KdsStatusUpdateDto(
      orderItemId: orderItemId,
      itemKdsStatus: targetStatus,
      orderId: 'ord-kds',
      orderStatus: OrderStatus.ready,
      orderPromoted: targetStatus == KdsStatus.ready,
    );
  }

  @override
  Future<PickupBoardDto> fetchPickupBoard(
    String outletId, {
    FulfillmentType? fulfillmentType,
  }) async =>
      PickupBoardDto(
        outletId: outletId,
        outletCode: 'JKT-SCBD',
        outletName: 'Ramu SCBD Flagship',
        preparing: <PickupTicketTileDto>[
          PickupTicketTileDto(
            displayCode: 'JKT-SCBD-010',
            fulfillmentType: FulfillmentType.pickup,
            orderStatus: OrderStatus.preparing,
            updatedAt: DateTime.utc(2026, 12, 19, 12),
          ),
        ],
        ready: <PickupTicketTileDto>[
          PickupTicketTileDto(
            displayCode: 'JKT-SCBD-008',
            fulfillmentType: FulfillmentType.pickup,
            orderStatus: OrderStatus.ready,
            updatedAt: DateTime.utc(2026, 12, 19, 12),
          ),
        ],
        generatedAt: DateTime.utc(2026, 12, 19, 12),
      );
}

AuthSessionState _staffSession(StaffRole role, String name) => AuthSessionState(
      accessToken: 'fake-jwt',
      profile: MeResponseDto(
        authUserId: 'auth-1',
        actorType: 'staff',
        staff: StaffProfileDto(
          id: 'st-1',
          outletId: 'out-1',
          fullName: name,
          email: 'staff@ramu.cafe',
          role: role,
          payType: 'hourly',
          payRate: 35000,
          hasPin: role == StaffRole.manager,
          isActive: true,
        ),
      ),
    );

void main() {
  testWidgets('login screen renders EN copy and toggles to ID', (tester) async {
    final fakeApi = _FakeRamuApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(fakeApi),
          kdsAutoPollEnabledProvider.overrideWithValue(false),
        ],
        child: const RamuPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in to Ramu'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Ramu'), findsOneWidget);
    expect(find.text('ID'), findsOneWidget);
  });

  testWidgets('cashier lands on POS, 86 item blocked, split payment captures',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = _FakeRamuApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(fakeApi),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(_staffSession(StaffRole.cashier, 'Budi')),
          ),
          kdsAutoPollEnabledProvider.overrideWithValue(false),
        ],
        child: const RamuPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iced Oat Latte'), findsOneWidget);
    expect(find.text('86 / Sold Out'), findsOneWidget);
    expect(find.text('3 left today'), findsOneWidget);
    expect(find.text('Sold out today'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    // Tap 86'd item -> cart stays empty
    await tester.tap(find.text('Matcha Cake'));
    await tester.pumpAndSettle();
    expect(find.text('Tap menu items to build an order.'), findsOneWidget);

    // Tap available item -> added to cart
    await tester.tap(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    expect(find.text('Submit & Pay'), findsOneWidget);

    // Submit & Pay opens Split Payment Dialog
    await tester.tap(find.text('Submit & Pay'));
    await tester.pumpAndSettle();
    expect(fakeApi.lastCreatedOrder, isNotNull);
    expect(find.text('Payment — JKT-SCBD-001'), findsOneWidget);

    // Split payment: set leg 1 to 20000, add leg 2 for remaining 24400
    final amountFields = find.widgetWithText(TextField, 'Amount');
    await tester.enterText(amountFields.first, '20000');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Split Method'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Capture Payment'));
    await tester.pumpAndSettle();

    expect(fakeApi.capturedLegs.length, 2);
    expect(fakeApi.capturedLegs[0].amount, 20000);
    expect(fakeApi.capturedLegs[1].amount, 24400);
    expect(find.text('Payment Captured — JKT-SCBD-001'), findsOneWidget);
    expect(find.text('Points earned: 4'), findsOneWidget);
    expect(find.text('Low-Stock Alerts'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);
  });

  testWidgets('barista lands directly on KDS, filters station, advances status',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = _FakeRamuApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(fakeApi),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(_staffSession(StaffRole.barista, 'Andi')),
          ),
          kdsAutoPollEnabledProvider.overrideWithValue(false),
        ],
        child: const RamuPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JKT-SCBD-009'), findsOneWidget);
    expect(find.text('1x Americano'), findsOneWidget);
    expect(find.text('1x Butter Croissant'), findsOneWidget);

    // Filter to Bar station -> hides kitchen item
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bar'));
    await tester.pumpAndSettle();
    expect(find.text('1x Americano'), findsOneWidget);
    expect(find.text('1x Butter Croissant'), findsNothing);

    // Advance bar item queued -> preparing
    await tester.tap(find.text('Start Prep'));
    await tester.pumpAndSettle();
    expect(fakeApi.advancedCalls, <String>['oi-bar->preparing']);
  });

  testWidgets('unauthenticated kiosk opens public Pickup Board', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = _FakeRamuApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(fakeApi),
          kdsAutoPollEnabledProvider.overrideWithValue(false),
          pickupBoardAutoPollEnabledProvider.overrideWithValue(false),
        ],
        child: const RamuPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pickup Board'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pickup Board'));
    await tester.pumpAndSettle();

    expect(find.text('Order Pickup Status'), findsOneWidget);
    expect(find.text('JKT-SCBD-010'), findsOneWidget);
    expect(find.text('JKT-SCBD-008'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);
  });
}
