import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';
import 'package:ramu_mobile/features/menu/table_qr_dialog.dart';
import 'package:ramu_mobile/main.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initial);

  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;
}

class _FakeMobileApiClient extends RamuApiClient {
  _FakeMobileApiClient()
      : super(
          env: const RamuEnv(
            apiBaseUrl: 'http://test/api/v1',
            supabaseUrl: '',
            supabaseAnonKey: '',
          ),
        );

  CreateOrderPayload? lastOrder;
  String? lastTableQrToken;
  int resolveTableQrCalls = 0;
  bool failResolveTableQr = false;
  TableQrOrderPayload? lastTableQrOrder;
  String? lastRedeemedRewardId;
  CreateReservationPayload? lastReservation;

  @override
  Future<TableQrContextDto> resolveTableQr(String qrToken) async {
    resolveTableQrCalls += 1;
    if (failResolveTableQr) {
      throw Exception('Table QR not found');
    }
    return TableQrContextDto(
      outlet: const OutletDto(
        id: 'out-1',
        code: 'JKT-SCBD',
        name: 'Ramu SCBD Flagship',
        address: 'SCBD Lot 8',
        timezone: 'Asia/Jakarta',
        currencyCode: 'IDR',
        taxRate: 0.11,
        loyaltyEarnDivisor: 10000,
        isActive: true,
      ),
      table: DiningTableDto(
        id: 'tbl-1',
        outletId: 'out-1',
        tableCode: 'T01',
        capacity: 2,
        status: 'available',
        qrToken: qrToken,
        isActive: true,
      ),
    );
  }

  @override
  Future<OrderDetailDto> createTableQrOrder(
    String qrToken,
    TableQrOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    lastTableQrToken = qrToken;
    lastTableQrOrder = payload;
    return OrderDetailDto(
      order: OrderDto(
        id: 'ord-qr-1',
        outletId: 'out-1',
        ticketNumber: 5,
        displayCode: 'JKT-SCBD-005',
        diningTableId: 'tbl-1',
        channel: OrderChannel.tableQr,
        fulfillmentType: FulfillmentType.dineIn,
        status: OrderStatus.pendingPayment,
        currencyCode: 'IDR',
        subtotalAmount: 42000,
        discountAmount: 0,
        taxRate: 0.11,
        taxAmount: 4620,
        totalAmount: 46620,
        pointsEarned: 0,
        createdAt: DateTime.utc(2026, 12, 19),
      ),
      items: const <OrderItemDetailDto>[],
    );
  }

  @override
  Future<List<OutletDto>> fetchOutlets() async => const <OutletDto>[
        OutletDto(
          id: 'out-1',
          code: 'JKT-SCBD',
          name: 'Ramu SCBD Flagship',
          address: 'SCBD Lot 8',
          timezone: 'Asia/Jakarta',
          currencyCode: 'IDR',
          taxRate: 0.11,
          loyaltyEarnDivisor: 10000,
          isActive: true,
        ),
      ];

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
                sku: 'COF-LATTE',
                name: 'Iced Oat Latte',
                basePrice: 42000,
                effectivePrice: 42000,
                isAvailable: true,
                portionsLeft: 3,
                imageStoragePath: 'menu-images/iced-oat-latte.jpg',
                modifiers: <ModifierOptionDto>[],
              ),
              MenuItemDto(
                id: 'item-2',
                sku: 'PST-CAKE',
                name: 'Matcha Cake',
                basePrice: 35000,
                effectivePrice: 35000,
                isAvailable: false,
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
  Future<List<PromoDto>> fetchPromos({String? outletId}) async =>
      <PromoDto>[
        PromoDto(
          id: 'pr-1',
          outletId: null,
          title: 'Ramu Roastery Launch',
          body: 'Global launch promo.',
          imageStoragePath: 'promo-banners/launch.jpg',
          startsAt: DateTime.utc(2026, 12, 1),
          endsAt: DateTime.utc(2027, 1, 1),
          isActive: true,
        ),
        PromoDto(
          id: 'pr-2',
          outletId: 'out-1',
          title: 'SCBD Morning Ritual',
          body: 'Exclusive SCBD promo.',
          startsAt: DateTime.utc(2026, 12, 1),
          isActive: true,
        ),
      ];

  @override
  Future<List<RewardDto>> fetchPublicRewards() async => const <RewardDto>[
        RewardDto(
          id: 'rw-1',
          code: 'DISC10K',
          name: 'IDR 10k Off',
          rewardType: 'discount_coupon',
          pointsCost: 25,
          discountType: 'fixed',
          discountValue: 10000,
          validDays: 30,
          isActive: true,
        ),
        RewardDto(
          id: 'rw-2',
          code: 'RAMU_TOTE',
          name: 'Ramu Canvas Tote',
          rewardType: 'merch',
          pointsCost: 150,
          imageStoragePath: 'merch-images/tote.jpg',
          stockLimit: 20,
          stockRemaining: 10,
          validDays: 30,
          isActive: true,
        ),
      ];

  @override
  Future<CustomerLoyaltyDto> fetchCustomerLoyalty({
    int page = 1,
    int size = 20,
  }) async =>
      CustomerLoyaltyDto(
        customerId: 'cust-1',
        pointsBalance: 100,
        ledgerItems: <LoyaltyLedgerEntryDto>[
          LoyaltyLedgerEntryDto(
            id: 'led-1',
            customerId: 'cust-1',
            entryType: 'earn',
            pointsDelta: 100,
            balanceAfter: 100,
            reason: 'Welcome points',
            createdAt: DateTime.utc(2026, 12, 19),
          ),
        ],
        coupons: <CustomerCouponDto>[
          CustomerCouponDto(
            id: 'cpn-1',
            code: 'RMU-SAVE10',
            customerId: 'cust-1',
            rewardId: 'rw-1',
            rewardType: 'discount_coupon',
            discountType: 'fixed',
            discountValue: 10000,
            status: 'available',
            expiresAt: DateTime.utc(2027, 1, 19),
          ),
        ],
      );

  @override
  Future<CustomerCouponDto> redeemReward(String rewardId) async {
    lastRedeemedRewardId = rewardId;
    return CustomerCouponDto(
      id: 'cpn-new',
      code: 'RMU-NEW999',
      customerId: 'cust-1',
      rewardId: rewardId,
      rewardType: 'discount_coupon',
      status: 'available',
      expiresAt: DateTime.utc(2027, 1, 19),
    );
  }

  @override
  Future<OrderDetailDto> createCustomerOrder(
    CreateOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    lastOrder = payload;
    return OrderDetailDto(
      order: OrderDto(
        id: 'ord-1',
        outletId: payload.outletId,
        ticketNumber: 1,
        displayCode: 'JKT-SCBD-001',
        channel: OrderChannel.mobileApp,
        fulfillmentType: payload.fulfillmentType,
        status: OrderStatus.pendingPayment,
        currencyCode: 'IDR',
        subtotalAmount: 42000,
        discountAmount: 10000,
        taxRate: 0.11,
        taxAmount: 3520,
        totalAmount: 35520,
        pointsEarned: 0,
        createdAt: DateTime.utc(2026, 12, 19),
      ),
      items: const <OrderItemDetailDto>[],
    );
  }

  @override
  Future<List<OrderDto>> fetchCustomerOrders() async => const <OrderDto>[];

  @override
  Future<List<ReservationDto>> fetchCustomerReservations() async =>
      const <ReservationDto>[];

  @override
  Future<ReservationDto> createCustomerReservation(
    CreateReservationPayload payload,
  ) async {
    lastReservation = payload;
    return ReservationDto(
      id: 'res-1',
      outletId: payload.outletId,
      guestName: payload.guestName,
      partySize: payload.partySize,
      reservedFor: payload.reservedFor,
      status: 'pending',
      createdAt: DateTime.utc(2026, 12, 19),
    );
  }
}

AuthSessionState _customerSession() => const AuthSessionState(
      accessToken: 'fake-jwt',
      profile: MeResponseDto(
        authUserId: 'auth-cust-1',
        actorType: 'customer',
        customer: CustomerProfileDto(
          id: 'cust-1',
          authUserId: 'auth-cust-1',
          fullName: 'Ayu Lestari',
          email: 'member@ramu.cafe',
          phone: '+628123456789',
          pointsBalance: 100,
        ),
      ),
    );

void main() {
  testWidgets('guest renders Menu tab in EN and toggles to ID', (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ramuApiClientProvider.overrideWithValue(api)],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ramu Customer'), findsOneWidget);
    expect(find.text('Rewards'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Ramu Pelanggan'), findsOneWidget);
    expect(find.text('Hadiah'), findsOneWidget);
  });

  testWidgets('customer checkout disables 86 item, applies coupon, places order',
      (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_customerSession())),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 left today'), findsOneWidget);

    expect(find.text('Matcha Cake'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    // Tapping 86 item does not open cart bar
    await tester.ensureVisible(find.text('Matcha Cake'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matcha Cake'));
    await tester.pumpAndSettle();
    expect(find.text('View Cart'), findsNothing);

    // Tapping available item shows cart bar
    await tester.ensureVisible(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    expect(find.text('View Cart'), findsOneWidget);

    // Open Checkout Sheet
    await tester.tap(find.text('View Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout'), findsOneWidget);

    // Enter coupon code and place order
    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon code (optional)'),
      'RMU-SAVE10',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();

    expect(api.lastOrder, isNotNull);
    expect(api.lastOrder!.channel, OrderChannel.mobileApp);
    expect(api.lastOrder!.couponCode, 'RMU-SAVE10');
    expect(find.text('Order Placed — JKT-SCBD-001'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);
  });

  testWidgets('customer redeems reward from Rewards tab', (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_customerSession())),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();

    expect(find.text('100 pts'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);
    await tester.tap(find.text('Redeem').first);
    await tester.pumpAndSettle();

    expect(find.text('Redeem Reward'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(api.lastRedeemedRewardId, 'rw-1');
    expect(find.text('Redeemed! Coupon code: RMU-NEW999'), findsOneWidget);
  });

  testWidgets('customer browses promos and books a table reservation',
      (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(() => _FakeAuthController(_customerSession())),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Promos'));
    await tester.pumpAndSettle();
    expect(find.text('Ramu Roastery Launch'), findsOneWidget);
    expect(find.text('SCBD Morning Ritual'), findsOneWidget);

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book Table'));
    await tester.pumpAndSettle();

    expect(find.text('Book a Table'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(api.lastReservation, isNotNull);
    expect(api.lastReservation!.guestName, 'Ayu Lestari');
    expect(find.text('Reservation requested for Ayu Lestari.'), findsOneWidget);
  });

  testWidgets('guest orders dine-in anonymously via Table QR token',
      (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ramuApiClientProvider.overrideWithValue(api)],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.qr_code_scanner));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Table QR Token'),
      'jkt-scbd-t01',
    );
    await tester.tap(find.text('Start Table Order'));
    await tester.pumpAndSettle();

    expect(find.text('Table T01 • Ramu SCBD Flagship'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    await tester.ensureVisible(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();

    expect(api.lastTableQrToken, 'jkt-scbd-t01');
    expect(api.lastTableQrOrder, isNotNull);
    expect(find.text('Order Placed — JKT-SCBD-005'), findsOneWidget);
  });

  testWidgets('camera QR scanner extracts URL token and starts table order',
      (tester) async {
    final api = _FakeMobileApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          tableQrScannerBuilderProvider.overrideWithValue(
            (context, onCodeDetected) => Center(
              child: FilledButton(
                onPressed: () => onCodeDetected(
                  'https://ramu.cafe/qr?token=jkt-scbd-t01',
                ),
                child: const Text('Simulate Valid QR'),
              ),
            ),
          ),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.qr_code_scanner));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan QR with Camera'));
    await tester.pumpAndSettle();
    expect(find.text('Simulate Valid QR'), findsOneWidget);

    await tester.tap(find.text('Simulate Valid QR'));
    await tester.pumpAndSettle();

    expect(find.text('Table T01 • Ramu SCBD Flagship'), findsOneWidget);
    expect(find.byType(RamuMascot), findsWidgets);

    await tester.ensureVisible(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iced Oat Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();

    expect(api.lastTableQrToken, 'jkt-scbd-t01');
    expect(find.text('Order Placed — JKT-SCBD-005'), findsOneWidget);
  });

  testWidgets('invalid scanned QR avoids duplicate loop and supports retry',
      (tester) async {
    final api = _FakeMobileApiClient()..failResolveTableQr = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          tableQrScannerBuilderProvider.overrideWithValue(
            (context, onCodeDetected) => Center(
              child: FilledButton(
                onPressed: () => onCodeDetected('bad-qr-token'),
                child: const Text('Simulate Invalid QR'),
              ),
            ),
          ),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.qr_code_scanner));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan QR with Camera'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simulate Invalid QR'));
    await tester.pumpAndSettle();

    expect(
      find.text('Table QR token not found or inactive.'),
      findsOneWidget,
    );
    expect(api.resolveTableQrCalls, 1);

    // Duplicate scan of same failed token must be ignored.
    await tester.tap(find.text('Simulate Invalid QR'));
    await tester.pumpAndSettle();
    expect(api.resolveTableQrCalls, 1);

    // Tapping Scan Again clears the failed-token guard so retry succeeds.
    api.failResolveTableQr = false;
    await tester.tap(find.text('Scan Again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate Invalid QR'));
    await tester.pumpAndSettle();

    expect(api.resolveTableQrCalls, 2);
    expect(find.text('Table T01 • Ramu SCBD Flagship'), findsOneWidget);
  });

  testWidgets('renders public Supabase Storage URLs across Menu, Promos, Rewards',
      (tester) async {
    final api = _FakeMobileApiClient();
    final requestedUrls = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ramuApiClientProvider.overrideWithValue(api),
          ramuEnvProvider.overrideWithValue(
            const RamuEnv(
              apiBaseUrl: 'http://test/api/v1',
              supabaseUrl: 'https://demo.supabase.co',
              supabaseAnonKey: 'anon-key',
            ),
          ),
          ramuNetworkImageBuilderProvider.overrideWithValue(
            (context, imageUrl, fit, placeholder, errorWidget) {
              requestedUrls.add(imageUrl);
              return ColoredBox(
                color: Colors.amber.shade100,
                child: const Icon(Icons.image_outlined),
              );
            },
          ),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      requestedUrls,
      contains(
        'https://demo.supabase.co/storage/v1/object/public/menu-images/iced-oat-latte.jpg',
      ),
    );

    await tester.tap(find.text('Promos'));
    await tester.pumpAndSettle();
    expect(
      requestedUrls,
      contains(
        'https://demo.supabase.co/storage/v1/object/public/promo-banners/launch.jpg',
      ),
    );

    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    expect(
      requestedUrls,
      contains(
        'https://demo.supabase.co/storage/v1/object/public/merch-images/tote.jpg',
      ),
    );
  });

  testWidgets('shows graceful icon fallbacks when Supabase URL is unconfigured',
      (tester) async {
    final api = _FakeMobileApiClient();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ramuApiClientProvider.overrideWithValue(api)],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.restaurant_menu), findsWidgets);

    await tester.tap(find.text('Promos'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.campaign_outlined), findsWidgets);

    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });
}
