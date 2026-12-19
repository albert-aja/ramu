class OutletStockDto {
  const OutletStockDto({
    required this.inventoryItemId,
    required this.sku,
    required this.name,
    required this.itemType,
    required this.unit,
    required this.qtyOnHand,
    required this.reorderPoint,
    required this.lowStock,
  });

  factory OutletStockDto.fromJson(Map<String, dynamic> json) {
    return OutletStockDto(
      inventoryItemId: json['inventoryItemId'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      itemType: json['itemType'] as String,
      unit: json['unit'] as String,
      qtyOnHand: (json['qtyOnHand'] as num).toDouble(),
      reorderPoint: (json['reorderPoint'] as num).toDouble(),
      lowStock: (json['lowStock'] as bool?) ?? false,
    );
  }

  final String inventoryItemId;
  final String sku;
  final String name;
  final String itemType;
  final String unit;
  final double qtyOnHand;
  final double reorderPoint;
  final bool lowStock;
}

class RecipeItemDto {
  const RecipeItemDto({
    required this.id,
    required this.inventoryItemId,
    required this.qtyRequired,
    this.menuItemId,
    this.modifierOptionId,
  });

  factory RecipeItemDto.fromJson(Map<String, dynamic> json) {
    return RecipeItemDto(
      id: json['id'] as String,
      menuItemId: json['menuItemId'] as String?,
      modifierOptionId: json['modifierOptionId'] as String?,
      inventoryItemId: json['inventoryItemId'] as String,
      qtyRequired: (json['qtyRequired'] as num).toDouble(),
    );
  }

  final String id;
  final String? menuItemId;
  final String? modifierOptionId;
  final String inventoryItemId;
  final double qtyRequired;
}

class SupplierDto {
  const SupplierDto({
    required this.id,
    required this.name,
    required this.isActive,
    this.contactName,
    this.phone,
    this.email,
    this.address,
  });

  factory SupplierDto.fromJson(Map<String, dynamic> json) {
    return SupplierDto(
      id: json['id'] as String,
      name: json['name'] as String,
      contactName: json['contactName'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final bool isActive;
}

class PurchaseOrderDto {
  const PurchaseOrderDto({
    required this.id,
    required this.poNumber,
    required this.outletId,
    required this.supplierId,
    required this.status,
    required this.totalCost,
    required this.createdAt,
    this.notes,
    this.orderedAt,
    this.receivedAt,
  });

  factory PurchaseOrderDto.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderDto(
      id: json['id'] as String,
      poNumber: json['poNumber'] as String,
      outletId: json['outletId'] as String,
      supplierId: json['supplierId'] as String,
      status: json['status'] as String,
      totalCost: (json['totalCost'] as num).toDouble(),
      notes: json['notes'] as String?,
      orderedAt: json['orderedAt'] != null
          ? DateTime.parse(json['orderedAt'] as String)
          : null,
      receivedAt: json['receivedAt'] != null
          ? DateTime.parse(json['receivedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String poNumber;
  final String outletId;
  final String supplierId;
  final String status;
  final double totalCost;
  final String? notes;
  final DateTime? orderedAt;
  final DateTime? receivedAt;
  final DateTime createdAt;
}

class StockTransferDto {
  const StockTransferDto({
    required this.id,
    required this.transferNumber,
    required this.fromOutletId,
    required this.toOutletId,
    required this.status,
    required this.createdAt,
    this.notes,
    this.shippedAt,
    this.receivedAt,
  });

  factory StockTransferDto.fromJson(Map<String, dynamic> json) {
    return StockTransferDto(
      id: json['id'] as String,
      transferNumber: json['transferNumber'] as String,
      fromOutletId: json['fromOutletId'] as String,
      toOutletId: json['toOutletId'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      shippedAt: json['shippedAt'] != null
          ? DateTime.parse(json['shippedAt'] as String)
          : null,
      receivedAt: json['receivedAt'] != null
          ? DateTime.parse(json['receivedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String transferNumber;
  final String fromOutletId;
  final String toOutletId;
  final String status;
  final String? notes;
  final DateTime? shippedAt;
  final DateTime? receivedAt;
  final DateTime createdAt;
}
