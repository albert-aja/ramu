class OutletDto {
  const OutletDto({
    required this.id,
    required this.code,
    required this.name,
    required this.timezone,
    required this.currencyCode,
    required this.taxRate,
    required this.loyaltyEarnDivisor,
    required this.isActive,
    this.address,
  });

  factory OutletDto.fromJson(Map<String, dynamic> json) {
    return OutletDto(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      timezone: json['timezone'] as String,
      currencyCode: json['currencyCode'] as String,
      taxRate: (json['taxRate'] as num).toDouble(),
      loyaltyEarnDivisor: (json['loyaltyEarnDivisor'] as num).toDouble(),
      isActive: json['isActive'] as bool,
    );
  }

  final String id;
  final String code;
  final String name;
  final String? address;
  final String timezone;
  final String currencyCode;
  final double taxRate;
  final double loyaltyEarnDivisor;
  final bool isActive;
}
