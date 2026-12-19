import 'order_dto.dart';
import 'outlet_dto.dart';
import 'table_dto.dart';

class TableQrContextDto {
  const TableQrContextDto({
    required this.outlet,
    required this.table,
  });

  factory TableQrContextDto.fromJson(Map<String, dynamic> json) {
    return TableQrContextDto(
      outlet: OutletDto.fromJson(json['outlet'] as Map<String, dynamic>),
      table: DiningTableDto.fromJson(json['table'] as Map<String, dynamic>),
    );
  }

  final OutletDto outlet;
  final DiningTableDto table;
}

class TableQrOrderPayload {
  const TableQrOrderPayload({
    required this.items,
    this.couponCode,
    this.notes,
  });

  final List<OrderLinePayload> items;
  final String? couponCode;
  final String? notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((e) => e.toJson()).toList(),
        if (couponCode != null && couponCode!.trim().isNotEmpty)
          'couponCode': couponCode!.trim(),
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}
