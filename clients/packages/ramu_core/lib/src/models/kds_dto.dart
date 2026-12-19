import '../enums/ramu_enums.dart';

class KdsItemDto {
  const KdsItemDto({
    required this.id,
    required this.itemName,
    required this.station,
    required this.kdsStatus,
    required this.qty,
    required this.modifiers,
    this.notes,
  });

  factory KdsItemDto.fromJson(Map<String, dynamic> json) {
    final rawMods = (json['modifiers'] as List<dynamic>?) ?? const [];
    return KdsItemDto(
      id: json['id'] as String,
      itemName: json['itemName'] as String,
      station: PrepStation.fromWire(json['station'] as String),
      kdsStatus: KdsStatus.fromWire(json['kdsStatus'] as String),
      qty: (json['qty'] as num).toInt(),
      notes: json['notes'] as String?,
      modifiers: rawMods.map((e) => e.toString()).toList(),
    );
  }

  final String id;
  final String itemName;
  final PrepStation station;
  final KdsStatus kdsStatus;
  final int qty;
  final String? notes;
  final List<String> modifiers;
}

class KdsTicketDto {
  const KdsTicketDto({
    required this.orderId,
    required this.displayCode,
    required this.fulfillmentType,
    required this.orderStatus,
    required this.items,
    this.diningTableId,
    this.notes,
    this.paidAt,
  });

  factory KdsTicketDto.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return KdsTicketDto(
      orderId: json['orderId'] as String,
      displayCode: json['displayCode'] as String,
      fulfillmentType:
          FulfillmentType.fromWire(json['fulfillmentType'] as String),
      orderStatus: OrderStatus.fromWire(json['orderStatus'] as String),
      diningTableId: json['diningTableId'] as String?,
      notes: json['notes'] as String?,
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
      items: rawItems
          .map((e) => KdsItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String orderId;
  final String displayCode;
  final FulfillmentType fulfillmentType;
  final OrderStatus orderStatus;
  final String? diningTableId;
  final String? notes;
  final DateTime? paidAt;
  final List<KdsItemDto> items;
}

class KdsStatusUpdateDto {
  const KdsStatusUpdateDto({
    required this.orderItemId,
    required this.itemKdsStatus,
    required this.orderId,
    required this.orderStatus,
    required this.orderPromoted,
  });

  factory KdsStatusUpdateDto.fromJson(Map<String, dynamic> json) {
    return KdsStatusUpdateDto(
      orderItemId: json['orderItemId'] as String,
      itemKdsStatus: KdsStatus.fromWire(json['itemKdsStatus'] as String),
      orderId: json['orderId'] as String,
      orderStatus: OrderStatus.fromWire(json['orderStatus'] as String),
      orderPromoted: (json['orderPromoted'] as bool?) ?? false,
    );
  }

  final String orderItemId;
  final KdsStatus itemKdsStatus;
  final String orderId;
  final OrderStatus orderStatus;
  final bool orderPromoted;
}
