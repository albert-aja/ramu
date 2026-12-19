import '../enums/ramu_enums.dart';

class PickupTicketTileDto {
  const PickupTicketTileDto({
    required this.displayCode,
    required this.fulfillmentType,
    required this.orderStatus,
    required this.updatedAt,
  });

  factory PickupTicketTileDto.fromJson(Map<String, dynamic> json) {
    return PickupTicketTileDto(
      displayCode: json['displayCode'] as String,
      fulfillmentType:
          FulfillmentType.fromWire(json['fulfillmentType'] as String),
      orderStatus: OrderStatus.fromWire(json['orderStatus'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String displayCode;
  final FulfillmentType fulfillmentType;
  final OrderStatus orderStatus;
  final DateTime updatedAt;
}

class PickupBoardDto {
  const PickupBoardDto({
    required this.outletId,
    required this.outletCode,
    required this.outletName,
    required this.preparing,
    required this.ready,
    required this.generatedAt,
  });

  factory PickupBoardDto.fromJson(Map<String, dynamic> json) {
    final rawPrep = (json['preparing'] as List<dynamic>?) ?? const <dynamic>[];
    final rawReady = (json['ready'] as List<dynamic>?) ?? const <dynamic>[];
    return PickupBoardDto(
      outletId: json['outletId'] as String,
      outletCode: json['outletCode'] as String,
      outletName: json['outletName'] as String,
      preparing: rawPrep
          .map((e) => PickupTicketTileDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      ready: rawReady
          .map((e) => PickupTicketTileDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }

  final String outletId;
  final String outletCode;
  final String outletName;
  final List<PickupTicketTileDto> preparing;
  final List<PickupTicketTileDto> ready;
  final DateTime generatedAt;
}
