import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';

void main() {
  test('parses ApiResponse<HealthResponse> envelope', () {
    final json = <String, dynamic>{
      'success': true,
      'data': <String, dynamic>{
        'status': 'UP',
        'service': 'ramu-api',
        'timestamp': '2026-12-19T12:00:00Z',
      },
      'timestamp': '2026-12-19T12:00:00Z',
    };

    final res = ApiResponse<HealthResponse>.fromJson(
      json,
      (raw) => HealthResponse.fromJson(raw! as Map<String, dynamic>),
    );

    expect(res.success, isTrue);
    expect(res.data?.isUp, isTrue);
    expect(res.data?.service, 'ramu-api');
  });

  test('parses OrderStatusEventDto wire enums', () {
    final dto = OrderStatusEventDto.fromJson(<String, dynamic>{
      'id': '00000000-0000-0000-0000-000000000001',
      'outlet_id': '00000000-0000-0000-0000-000000000002',
      'order_id': '00000000-0000-0000-0000-000000000003',
      'display_code': 'JKT-SCBD-001',
      'fulfillment_type': 'pickup',
      'order_status': 'ready',
      'station': 'bar',
      'item_kds_status': 'ready',
      'event_type': 'ORDER_READY',
      'created_at': '2026-12-19T12:01:00Z',
    });

    expect(dto.fulfillmentType, FulfillmentType.pickup);
    expect(dto.orderStatus, OrderStatus.ready);
    expect(dto.station, PrepStation.bar);
    expect(dto.itemKdsStatus, KdsStatus.ready);
  });

  test('parses MeResponseDto for staff profile', () {
    final me = MeResponseDto.fromJson(<String, dynamic>{
      'authUserId': '00000000-0000-0000-0000-000000000010',
      'actorType': 'staff',
      'staff': <String, dynamic>{
        'id': '00000000-0000-0000-0000-000000000011',
        'outletId': '00000000-0000-0000-0000-000000000012',
        'fullName': 'Budi Santoso',
        'email': 'cashier.scbd@ramu.cafe',
        'role': 'cashier',
        'payType': 'hourly',
        'payRate': 35000,
        'hasPin': false,
        'isActive': true,
      },
    });

    expect(me.isStaff, isTrue);
    expect(me.staff?.role, StaffRole.cashier);
    expect(me.staff?.fullName, 'Budi Santoso');
  });

  test('parses OutletMenuDto with price override and modifiers', () {
    final menu = OutletMenuDto.fromJson(<String, dynamic>{
      'outletId': 'o1',
      'categories': [
        <String, dynamic>{
          'id': 'c1',
          'name': 'Coffee',
          'station': 'bar',
          'sortOrder': 1,
          'items': [
            <String, dynamic>{
              'id': 'i1',
              'sku': 'COF-1',
              'name': 'Americano',
              'basePrice': 30000,
              'effectivePrice': 28000,
              'isAvailable': true,
              'modifiers': [
                <String, dynamic>{
                  'id': 'm1',
                  'groupName': 'espresso',
                  'name': 'Extra Shot',
                  'priceDelta': 10000,
                },
              ],
            },
          ],
        },
      ],
    });

    final item = menu.categories.first.items.first;
    expect(item.hasPriceOverride, isTrue);
    expect(item.modifiers.first.name, 'Extra Shot');
  });

  test('parses OrderDetailDto and PaymentCaptureResultDto with low stock alert', () {
    final orderDetail = OrderDetailDto.fromJson(<String, dynamic>{
      'order': <String, dynamic>{
        'id': 'ord1',
        'outletId': 'o1',
        'ticketNumber': 1,
        'displayCode': 'SCBD-001',
        'channel': 'pos',
        'fulfillmentType': 'dine_in',
        'status': 'pending_payment',
        'currencyCode': 'IDR',
        'subtotalAmount': 50000,
        'discountAmount': 0,
        'taxRate': 0.11,
        'taxAmount': 5500,
        'totalAmount': 55500,
        'pointsEarned': 0,
        'createdAt': '2026-12-19T12:00:00Z',
      },
      'items': [
        <String, dynamic>{
          'item': <String, dynamic>{
            'id': 'oi1',
            'orderId': 'ord1',
            'menuItemId': 'i1',
            'itemName': 'Latte',
            'station': 'bar',
            'kdsStatus': 'queued',
            'qty': 1,
            'unitPrice': 40000,
            'modifierTotal': 10000,
            'lineTotal': 50000,
          },
          'modifiers': <dynamic>[],
        },
      ],
    });

    expect(orderDetail.order.totalAmount, 55500);
    expect(orderDetail.items.first.item.station, PrepStation.bar);

    final capture = PaymentCaptureResultDto.fromJson(<String, dynamic>{
      'orderId': 'ord1',
      'displayCode': 'SCBD-001',
      'orderStatus': 'queued',
      'totalPaid': 55500,
      'pointsEarned': 5,
      'payments': [
        <String, dynamic>{
          'id': 'p1',
          'orderId': 'ord1',
          'method': 'cash',
          'amount': 25500,
          'status': 'paid',
        },
        <String, dynamic>{
          'id': 'p2',
          'orderId': 'ord1',
          'method': 'ewallet_qr',
          'amount': 30000,
          'status': 'paid',
          'externalRef': 'QR-123',
        },
      ],
      'lowStockAlerts': [
        <String, dynamic>{
          'inventoryItemId': 'inv1',
          'sku': 'ING-BEANS',
          'name': 'Espresso Beans',
          'qtyAfter': -17.0,
          'reorderPoint': 100.0,
        },
      ],
    });

    expect(capture.pointsEarned, 5);
    expect(capture.payments.length, 2);
    expect(capture.lowStockAlerts.first.qtyAfter, -17.0);
  });

  test('parses KdsTicketDto', () {
    final ticket = KdsTicketDto.fromJson(<String, dynamic>{
      'orderId': 'ord1',
      'displayCode': 'SCBD-001',
      'fulfillmentType': 'pickup',
      'orderStatus': 'preparing',
      'items': [
        <String, dynamic>{
          'id': 'oi1',
          'itemName': 'Latte',
          'station': 'bar',
          'kdsStatus': 'preparing',
          'qty': 2,
          'modifiers': ['Oat Milk'],
        },
      ],
    });

    expect(ticket.items.first.modifiers, ['Oat Milk']);
    expect(ticket.items.first.kdsStatus, KdsStatus.preparing);
  });

  test('IdempotencyKey generates valid v4 UUIDs', () {
    final k1 = IdempotencyKey.generate();
    final k2 = IdempotencyKey.generate();
    final uuidV4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(uuidV4.hasMatch(k1), isTrue);
    expect(uuidV4.hasMatch(k2), isTrue);
    expect(k1, isNot(k2));
  });

  test('CurrencyFormatter formats IDR and USD', () {
    final idr = CurrencyFormatter.formatMoney(45000, 'IDR');
    final usd = CurrencyFormatter.formatMoney(12.5, 'USD', locale: 'en_US');
    expect(idr, contains('IDR'));
    expect(idr, contains('45'));
    expect(usd, contains('USD 12.50'));
  });

  test('parses PromoDto', () {
    final promo = PromoDto.fromJson(<String, dynamic>{
      'id': 'pr-1',
      'outletId': null,
      'title': 'Launch Promo',
      'body': 'Welcome!',
      'startsAt': '2026-12-19T00:00:00Z',
      'endsAt': '2026-12-31T23:59:59Z',
      'isActive': true,
    });
    expect(promo.isGlobal, isTrue);
    expect(promo.title, 'Launch Promo');
  });

  test('parses CustomerLoyaltyDto with PageResponse ledger and coupons', () {
    final loyalty = CustomerLoyaltyDto.fromJson(<String, dynamic>{
      'customerId': 'cust-1',
      'pointsBalance': 120,
      'ledger': <String, dynamic>{
        'items': [
          <String, dynamic>{
            'id': 'led-1',
            'customerId': 'cust-1',
            'entryType': 'earn',
            'pointsDelta': 20,
            'balanceAfter': 120,
            'reason': 'Order earn',
            'createdAt': '2026-12-19T12:00:00Z',
          },
        ],
        'page': 1,
        'size': 20,
        'total': 1,
        'totalPages': 1,
      },
      'coupons': [
        <String, dynamic>{
          'id': 'cpn-1',
          'code': 'RMU-ABC123',
          'customerId': 'cust-1',
          'rewardId': 'rw-1',
          'rewardType': 'discount_coupon',
          'discountType': 'fixed',
          'discountValue': 10000,
          'status': 'available',
          'expiresAt': '2027-01-19T00:00:00Z',
        },
      ],
    });

    expect(loyalty.pointsBalance, 120);
    expect(loyalty.ledgerItems.single.pointsDelta, 20);
    expect(loyalty.coupons.single.isAvailable, isTrue);
  });

  test('parses RewardDto and ReservationDto payload', () {
    final reward = RewardDto.fromJson(<String, dynamic>{
      'id': 'rw-1',
      'code': 'RAMU_TOTE',
      'name': 'Ramu Canvas Tote',
      'rewardType': 'merch',
      'pointsCost': 150,
      'stockLimit': 10,
      'stockRemaining': 0,
      'validDays': 30,
      'isActive': true,
    });
    expect(reward.isOutOfStock, isTrue);

    final payload = CreateReservationPayload(
      outletId: 'out-1',
      guestName: 'Ayu',
      partySize: 4,
      reservedFor: DateTime.utc(2026, 12, 20, 12, 0),
    );
    expect(payload.toJson()['partySize'], 4);
    expect(payload.toJson()['reservedFor'], '2026-12-20T12:00:00.000Z');
  });

  test('parses admin DTOs: stock, PO, transfer, shift, PnL, ledger, audit', () {
    final stock = OutletStockDto.fromJson(<String, dynamic>{
      'inventoryItemId': 'inv-1',
      'sku': 'ING-BEANS',
      'name': 'Espresso Beans',
      'itemType': 'ingredient',
      'unit': 'g',
      'qtyOnHand': -12.5,
      'reorderPoint': 500,
      'lowStock': true,
    });
    expect(stock.lowStock, isTrue);
    expect(stock.qtyOnHand, -12.5);

    final po = PurchaseOrderDto.fromJson(<String, dynamic>{
      'id': 'po-1',
      'poNumber': 'PO-123',
      'outletId': 'out-1',
      'supplierId': 'sup-1',
      'status': 'ordered',
      'totalCost': 250000,
      'createdAt': '2026-12-19T10:00:00Z',
    });
    expect(po.status, 'ordered');

    final tr = StockTransferDto.fromJson(<String, dynamic>{
      'id': 'tr-1',
      'transferNumber': 'TRF-1',
      'fromOutletId': 'out-1',
      'toOutletId': 'out-2',
      'status': 'in_transit',
      'createdAt': '2026-12-19T10:00:00Z',
    });
    expect(tr.toOutletId, 'out-2');

    final shift = StaffShiftDto.fromJson(<String, dynamic>{
      'id': 'sh-1',
      'staffId': 'st-1',
      'outletId': 'out-1',
      'scheduledStart': '2026-12-19T01:00:00Z',
      'scheduledEnd': '2026-12-19T09:00:00Z',
      'status': 'scheduled',
    });
    expect(shift.status, 'scheduled');

    final pnl = PnlSummaryDto.fromJson(<String, dynamic>{
      'outletId': 'out-1',
      'fromDate': '2026-12-01',
      'toDate': '2026-12-19',
      'totalIncome': 500000,
      'totalExpense': 200000,
      'netProfit': 300000,
      'breakdown': [
        <String, dynamic>{
          'entryType': 'income',
          'category': 'sales',
          'totalAmount': 500000,
        },
      ],
    });
    expect(pnl.netProfit, 300000);
    expect(pnl.breakdown.single.category, 'sales');

    final audit = AuditLogDto.fromJson(<String, dynamic>{
      'id': 'au-1',
      'action': 'INVENTORY_MANUAL_ADJUST',
      'entityType': 'outlet_inventory',
      'payload': <String, dynamic>{'reason': 'Spill correction'},
      'createdAt': '2026-12-19T11:00:00Z',
    });
    expect(audit.payload['reason'], 'Spill correction');
  });

  test('parses TableQrContextDto, TableQrOrderPayload, and PickupBoardDto', () {
    final ctx = TableQrContextDto.fromJson(<String, dynamic>{
      'outlet': <String, dynamic>{
        'id': 'out-1',
        'code': 'JKT-SCBD',
        'name': 'Ramu SCBD',
        'timezone': 'Asia/Jakarta',
        'currencyCode': 'IDR',
        'taxRate': 0.11,
        'loyaltyEarnDivisor': 10000,
        'isActive': true,
      },
      'table': <String, dynamic>{
        'id': 'tbl-1',
        'outletId': 'out-1',
        'tableCode': 'T01',
        'capacity': 4,
        'status': 'available',
        'qrToken': 'jkt-scbd-t01',
        'isActive': true,
      },
    });
    expect(ctx.table.qrToken, 'jkt-scbd-t01');

    const payload = TableQrOrderPayload(
      items: <OrderLinePayload>[OrderLinePayload(menuItemId: 'i1', qty: 2)],
      notes: 'no ice',
    );
    expect(payload.toJson()['notes'], 'no ice');

    final board = PickupBoardDto.fromJson(<String, dynamic>{
      'outletId': 'out-1',
      'outletCode': 'JKT-SCBD',
      'outletName': 'Ramu SCBD',
      'preparing': [
        <String, dynamic>{
          'displayCode': 'JKT-SCBD-010',
          'fulfillmentType': 'pickup',
          'orderStatus': 'preparing',
          'updatedAt': '2026-12-19T12:00:00Z',
        },
      ],
      'ready': [
        <String, dynamic>{
          'displayCode': 'JKT-SCBD-008',
          'fulfillmentType': 'dine_in',
          'orderStatus': 'ready',
          'updatedAt': '2026-12-19T12:01:00Z',
        },
      ],
      'generatedAt': '2026-12-19T12:02:00Z',
    });
    expect(board.preparing.single.displayCode, 'JKT-SCBD-010');
    expect(board.ready.single.orderStatus, OrderStatus.ready);
  });

  test('every RamuMascotPose points to an existing bundled JPG asset', () {
    for (final pose in RamuMascotPose.values) {
      expect(pose.assetPath, startsWith('assets/mascots/'));
      expect(pose.assetPath, endsWith('.jpg'));
      expect(
        File(pose.assetPath).existsSync(),
        isTrue,
        reason: 'Missing mascot asset for $pose: ${pose.assetPath}',
      );
    }
  });

  testWidgets('RamuMascot and RamuMascotEmptyState load ramu_core asset',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RamuMascotEmptyState(
            pose: RamuMascotPose.baristaWelcome,
            message: 'Empty state message',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(RamuMascot), findsOneWidget);
    expect(find.text('Empty state message'), findsOneWidget);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    final asset = image.image as AssetImage;
    expect(asset.package, 'ramu_core');
    expect(asset.assetName, RamuMascotPose.baristaWelcome.assetPath);
  });
}
