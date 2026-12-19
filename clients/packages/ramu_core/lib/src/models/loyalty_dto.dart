class RewardDto {
  const RewardDto({
    required this.id,
    required this.code,
    required this.name,
    required this.rewardType,
    required this.pointsCost,
    required this.validDays,
    required this.isActive,
    this.description,
    this.discountType,
    this.discountValue,
    this.freeMenuItemId,
    this.imageStoragePath,
    this.stockLimit,
    this.stockRemaining,
  });

  factory RewardDto.fromJson(Map<String, dynamic> json) {
    return RewardDto(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      rewardType: json['rewardType'] as String,
      pointsCost: (json['pointsCost'] as num).toInt(),
      discountType: json['discountType'] as String?,
      discountValue: (json['discountValue'] as num?)?.toDouble(),
      freeMenuItemId: json['freeMenuItemId'] as String?,
      imageStoragePath: json['imageStoragePath'] as String?,
      stockLimit: (json['stockLimit'] as num?)?.toInt(),
      stockRemaining: (json['stockRemaining'] as num?)?.toInt(),
      validDays: (json['validDays'] as num?)?.toInt() ?? 30,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String code;
  final String name;
  final String? description;
  final String rewardType;
  final int pointsCost;
  final String? discountType;
  final double? discountValue;
  final String? freeMenuItemId;
  final String? imageStoragePath;
  final int? stockLimit;
  final int? stockRemaining;
  final int validDays;
  final bool isActive;

  bool get isOutOfStock => stockRemaining != null && stockRemaining! <= 0;
}

class CustomerCouponDto {
  const CustomerCouponDto({
    required this.id,
    required this.code,
    required this.customerId,
    required this.rewardId,
    required this.rewardType,
    required this.status,
    required this.expiresAt,
    this.discountType,
    this.discountValue,
    this.freeMenuItemId,
    this.redeemedOrderId,
    this.usedAt,
  });

  factory CustomerCouponDto.fromJson(Map<String, dynamic> json) {
    return CustomerCouponDto(
      id: json['id'] as String,
      code: json['code'] as String,
      customerId: json['customerId'] as String,
      rewardId: json['rewardId'] as String,
      rewardType: json['rewardType'] as String,
      discountType: json['discountType'] as String?,
      discountValue: (json['discountValue'] as num?)?.toDouble(),
      freeMenuItemId: json['freeMenuItemId'] as String?,
      status: json['status'] as String,
      redeemedOrderId: json['redeemedOrderId'] as String?,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      usedAt: json['usedAt'] != null
          ? DateTime.parse(json['usedAt'] as String)
          : null,
    );
  }

  final String id;
  final String code;
  final String customerId;
  final String rewardId;
  final String rewardType;
  final String? discountType;
  final double? discountValue;
  final String? freeMenuItemId;
  final String status;
  final String? redeemedOrderId;
  final DateTime expiresAt;
  final DateTime? usedAt;

  bool get isAvailable => status == 'available';
}

class LoyaltyLedgerEntryDto {
  const LoyaltyLedgerEntryDto({
    required this.id,
    required this.customerId,
    required this.entryType,
    required this.pointsDelta,
    required this.balanceAfter,
    required this.createdAt,
    this.outletId,
    this.orderId,
    this.rewardId,
    this.reason,
  });

  factory LoyaltyLedgerEntryDto.fromJson(Map<String, dynamic> json) {
    return LoyaltyLedgerEntryDto(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      outletId: json['outletId'] as String?,
      orderId: json['orderId'] as String?,
      rewardId: json['rewardId'] as String?,
      entryType: json['entryType'] as String,
      pointsDelta: (json['pointsDelta'] as num).toInt(),
      balanceAfter: (json['balanceAfter'] as num).toInt(),
      reason: json['reason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String customerId;
  final String? outletId;
  final String? orderId;
  final String? rewardId;
  final String entryType;
  final int pointsDelta;
  final int balanceAfter;
  final String? reason;
  final DateTime createdAt;
}

class CustomerLoyaltyDto {
  const CustomerLoyaltyDto({
    required this.customerId,
    required this.pointsBalance,
    required this.ledgerItems,
    required this.coupons,
  });

  factory CustomerLoyaltyDto.fromJson(Map<String, dynamic> json) {
    final ledgerObj = json['ledger'];
    final rawLedgerItems = ledgerObj is Map<String, dynamic>
        ? ((ledgerObj['items'] as List<dynamic>?) ?? const <dynamic>[])
        : const <dynamic>[];
    final rawCoupons =
        (json['coupons'] as List<dynamic>?) ?? const <dynamic>[];

    return CustomerLoyaltyDto(
      customerId: json['customerId'] as String,
      pointsBalance: (json['pointsBalance'] as num).toInt(),
      ledgerItems: rawLedgerItems
          .map((e) => LoyaltyLedgerEntryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      coupons: rawCoupons
          .map((e) => CustomerCouponDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String customerId;
  final int pointsBalance;
  final List<LoyaltyLedgerEntryDto> ledgerItems;
  final List<CustomerCouponDto> coupons;
}
