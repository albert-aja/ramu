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
}
