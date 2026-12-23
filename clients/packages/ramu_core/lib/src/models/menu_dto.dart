import '../enums/ramu_enums.dart';

class ModifierOptionDto {
  const ModifierOptionDto({
    required this.id,
    required this.groupName,
    required this.name,
    required this.priceDelta,
  });

  factory ModifierOptionDto.fromJson(Map<String, dynamic> json) {
    return ModifierOptionDto(
      id: json['id'] as String,
      groupName: json['groupName'] as String,
      name: json['name'] as String,
      priceDelta: (json['priceDelta'] as num).toDouble(),
    );
  }

  final String id;
  final String groupName;
  final String name;
  final double priceDelta;
}

class MenuItemDto {
  const MenuItemDto({
    required this.id,
    required this.sku,
    required this.name,
    required this.basePrice,
    required this.effectivePrice,
    required this.isAvailable,
    required this.modifiers,
    this.description,
    this.imageStoragePath,
    this.portionsLeft,
  });

  factory MenuItemDto.fromJson(Map<String, dynamic> json) {
    final rawMods = (json['modifiers'] as List<dynamic>?) ?? const [];
    return MenuItemDto(
      id: json['id'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      basePrice: (json['basePrice'] as num).toDouble(),
      effectivePrice: (json['effectivePrice'] as num).toDouble(),
      isAvailable: (json['isAvailable'] as bool?) ?? true,
      imageStoragePath: json['imageStoragePath'] as String?,
      portionsLeft: (json['portionsLeft'] as num?)?.toInt(),
      modifiers: rawMods
          .map((e) => ModifierOptionDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String sku;
  final String name;
  final String? description;
  final double basePrice;
  final double effectivePrice;
  final bool isAvailable;
  final String? imageStoragePath;
  final List<ModifierOptionDto> modifiers;

  /// Portions left today; null when the item has no daily cap.
  final int? portionsLeft;

  bool get isSoldOutToday => portionsLeft != null && portionsLeft! <= 0;

  /// Neither 86'd nor out of today's portions.
  bool get canOrder => isAvailable && !isSoldOutToday;

  bool get hasPriceOverride => effectivePrice != basePrice;
}

class MenuCategoryDto {
  const MenuCategoryDto({
    required this.id,
    required this.name,
    required this.station,
    required this.sortOrder,
    required this.items,
  });

  factory MenuCategoryDto.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return MenuCategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      station: PrepStation.fromWire(json['station'] as String),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      items: rawItems
          .map((e) => MenuItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String name;
  final PrepStation station;
  final int sortOrder;
  final List<MenuItemDto> items;
}

class OutletMenuDto {
  const OutletMenuDto({
    required this.outletId,
    required this.categories,
  });

  factory OutletMenuDto.fromJson(Map<String, dynamic> json) {
    final rawCats = (json['categories'] as List<dynamic>?) ?? const [];
    return OutletMenuDto(
      outletId: json['outletId'] as String,
      categories: rawCats
          .map((e) => MenuCategoryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String outletId;
  final List<MenuCategoryDto> categories;
}
