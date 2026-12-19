class AuditLogDto {
  const AuditLogDto({
    required this.id,
    required this.action,
    required this.entityType,
    required this.payload,
    required this.createdAt,
    this.actorStaffId,
    this.outletId,
    this.entityId,
  });

  factory AuditLogDto.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['payload'];
    return AuditLogDto(
      id: json['id'] as String,
      actorStaffId: json['actorStaffId'] as String?,
      outletId: json['outletId'] as String?,
      action: json['action'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String?,
      payload: rawPayload is Map<String, dynamic>
          ? rawPayload
          : const <String, dynamic>{},
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String? actorStaffId;
  final String? outletId;
  final String action;
  final String entityType;
  final String? entityId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
}
