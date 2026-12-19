class DiningTableDto {
  const DiningTableDto({
    required this.id,
    required this.outletId,
    required this.tableCode,
    required this.capacity,
    required this.status,
    required this.isActive,
    this.qrToken,
  });

  factory DiningTableDto.fromJson(Map<String, dynamic> json) {
    return DiningTableDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String,
      tableCode: json['tableCode'] as String,
      capacity: (json['capacity'] as num).toInt(),
      status: json['status'] as String,
      qrToken: json['qrToken'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String outletId;
  final String tableCode;
  final int capacity;
  final String status;
  final String? qrToken;
  final bool isActive;
}
