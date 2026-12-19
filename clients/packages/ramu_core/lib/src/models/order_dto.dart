import '../enums/ramu_enums.dart';

class OrderItemModifierDto {
  const OrderItemModifierDto({
    required this.id,
    required this.orderItemId,
    required this.modifierOptionId,
    required this.groupName,
    required this.modifierName,
    required this.priceDelta,
  });

  factory OrderItemModifierDto.fromJson(Map<String, dynamic> json) {
    return OrderItemModifierDto(
      id: json['id'] as String,
      orderItemId: json['orderItemId'] as String,
      modifierOptionId: json['modifierOptionId'] as String,
      groupName: json['groupName'] as String,
      modifierName: json['modifierName'] as String,
      priceDelta: (json['priceDelta'] as num).toDouble(),
    );
  }

  final String id;
  final String orderItemId;
  final String modifierOptionId;
  final String groupName;
  final String modifierName;
  final double priceDelta;
}

class OrderItemDto {
  const OrderItemDto({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.itemName,
    required this.station,
    required this.kdsStatus,
    required this.qty,
    required this.unitPrice,
    required this.modifierTotal,
    required this.lineTotal,
    this.notes,
  });

  factory OrderItemDto.fromJson(Map<String, dynamic> json) {
    return OrderItemDto(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      menuItemId: json['menuItemId'] as String,
      itemName: json['itemName'] as String,
      station: PrepStation.fromWire(json['station'] as String),
      kdsStatus: KdsStatus.fromWire(json['kdsStatus'] as String),
      qty: (json['qty'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      modifierTotal: (json['modifierTotal'] as num).toDouble(),
      lineTotal: (json['lineTotal'] as num).toDouble(),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String orderId;
  final String menuItemId;
  final String itemName;
  final PrepStation station;
  final KdsStatus kdsStatus;
  final int qty;
  final double unitPrice;
  final double modifierTotal;
  final double lineTotal;
  final String? notes;
}

class OrderItemDetailDto {
  const OrderItemDetailDto({
    required this.item,
    required this.modifiers,
  });

  factory OrderItemDetailDto.fromJson(Map<String, dynamic> json) {
    final rawMods = (json['modifiers'] as List<dynamic>?) ?? const [];
    return OrderItemDetailDto(
      item: OrderItemDto.fromJson(json['item'] as Map<String, dynamic>),
      modifiers: rawMods
          .map((e) => OrderItemModifierDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final OrderItemDto item;
  final List<OrderItemModifierDto> modifiers;
}

class OrderDto {
  const OrderDto({
    required this.id,
    required this.outletId,
    required this.ticketNumber,
    required this.displayCode,
    required this.channel,
    required this.fulfillmentType,
    required this.status,
    required this.currencyCode,
    required this.subtotalAmount,
    required this.discountAmount,
    required this.taxRate,
    required this.taxAmount,
    required this.totalAmount,
    required this.pointsEarned,
    required this.createdAt,
    this.customerId,
    this.diningTableId,
    this.notes,
  });

  factory OrderDto.fromJson(Map<String, dynamic> json) {
    return OrderDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String,
      ticketNumber: (json['ticketNumber'] as num).toInt(),
      displayCode: json['displayCode'] as String,
      customerId: json['customerId'] as String?,
      diningTableId: json['diningTableId'] as String?,
      channel: OrderChannel.fromWire(json['channel'] as String),
      fulfillmentType:
          FulfillmentType.fromWire(json['fulfillmentType'] as String),
      status: OrderStatus.fromWire(json['status'] as String),
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      subtotalAmount: (json['subtotalAmount'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      taxRate: (json['taxRate'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      pointsEarned: (json['pointsEarned'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String outletId;
  final int ticketNumber;
  final String displayCode;
  final String? customerId;
  final String? diningTableId;
  final OrderChannel channel;
  final FulfillmentType fulfillmentType;
  final OrderStatus status;
  final String currencyCode;
  final double subtotalAmount;
  final double discountAmount;
  final double taxRate;
  final double taxAmount;
  final double totalAmount;
  final int pointsEarned;
  final String? notes;
  final DateTime createdAt;
}

class OrderDetailDto {
  const OrderDetailDto({
    required this.order,
    required this.items,
  });

  factory OrderDetailDto.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return OrderDetailDto(
      order: OrderDto.fromJson(json['order'] as Map<String, dynamic>),
      items: rawItems
          .map((e) => OrderItemDetailDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final OrderDto order;
  final List<OrderItemDetailDto> items;
}

class OrderLinePayload {
  const OrderLinePayload({
    required this.menuItemId,
    required this.qty,
    this.modifierOptionIds = const [],
    this.notes,
  });

  final String menuItemId;
  final int qty;
  final List<String> modifierOptionIds;
  final String? notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'menuItemId': menuItemId,
        'qty': qty,
        'modifierOptionIds': modifierOptionIds,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}

class CreateOrderPayload {
  const CreateOrderPayload({
    required this.outletId,
    required this.channel,
    required this.fulfillmentType,
    required this.items,
    this.customerId,
    this.diningTableId,
    this.couponCode,
    this.notes,
  });

  final String outletId;
  final OrderChannel channel;
  final FulfillmentType fulfillmentType;
  final List<OrderLinePayload> items;
  final String? customerId;
  final String? diningTableId;
  final String? couponCode;
  final String? notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'outletId': outletId,
        'channel': channel.wireValue,
        'fulfillmentType': fulfillmentType.wireValue,
        'items': items.map((e) => e.toJson()).toList(),
        if (customerId != null) 'customerId': customerId,
        if (diningTableId != null) 'diningTableId': diningTableId,
        if (couponCode != null && couponCode!.trim().isNotEmpty)
          'couponCode': couponCode!.trim(),
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}
