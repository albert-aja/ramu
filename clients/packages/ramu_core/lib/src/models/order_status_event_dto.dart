import '../enums/ramu_enums.dart';

class OrderStatusEventDto {
  const OrderStatusEventDto({
    required this.id,
    required this.outletId,
    required this.orderId,
    required this.displayCode,
    required this.fulfillmentType,
    required this.orderStatus,
    required this.eventType,
    required this.createdAt,
    this.station,
    this.itemKdsStatus,
  });

  factory OrderStatusEventDto.fromJson(Map<String, dynamic> json) {
    final stationWire = json['station'] as String?;
    final kdsWire = json['item_kds_status'] as String?;
    return OrderStatusEventDto(
      id: json['id'] as String,
      outletId: json['outlet_id'] as String,
      orderId: json['order_id'] as String,
      displayCode: json['display_code'] as String,
      fulfillmentType:
          FulfillmentType.fromWire(json['fulfillment_type'] as String),
      orderStatus: OrderStatus.fromWire(json['order_status'] as String),
      station: stationWire != null ? PrepStation.fromWire(stationWire) : null,
      itemKdsStatus: kdsWire != null ? KdsStatus.fromWire(kdsWire) : null,
      eventType: json['event_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String outletId;
  final String orderId;
  final String displayCode;
  final FulfillmentType fulfillmentType;
  final OrderStatus orderStatus;
  final PrepStation? station;
  final KdsStatus? itemKdsStatus;
  final String eventType;
  final DateTime createdAt;
}
