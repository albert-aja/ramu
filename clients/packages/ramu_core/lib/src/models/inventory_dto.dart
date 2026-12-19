class InventoryItemDto {
  const InventoryItemDto({
    required this.id,
    required this.sku,
    required this.name,
    required this.itemType,
    required this.unit,
    required this.reorderPoint,
    required this.unitCost,
    required this.isActive,
  });

  factory InventoryItemDto.fromJson(Map<String, dynamic> json) {
    return InventoryItemDto(
      id: json['id'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      itemType: json['itemType'] as String,
      unit: json['unit'] as String,
      reorderPoint: (json['reorderPoint'] as num).toDouble(),
      unitCost: (json['unitCost'] as num).toDouble(),
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String sku;
  final String name;
  final String itemType;
  final String unit;
  final double reorderPoint;
  final double unitCost;
  final bool isActive;
}
