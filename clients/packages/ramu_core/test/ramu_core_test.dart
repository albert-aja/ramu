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
}
