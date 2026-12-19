class PromoDto {
  const PromoDto({
    required this.id,
    required this.title,
    required this.body,
    required this.startsAt,
    required this.isActive,
    this.outletId,
    this.imageStoragePath,
    this.endsAt,
  });

  factory PromoDto.fromJson(Map<String, dynamic> json) {
    return PromoDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String?,
      title: json['title'] as String,
      body: json['body'] as String,
      imageStoragePath: json['imageStoragePath'] as String?,
      startsAt: DateTime.parse(json['startsAt'] as String),
      endsAt: json['endsAt'] != null
          ? DateTime.parse(json['endsAt'] as String)
          : null,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String? outletId;
  final String title;
  final String body;
  final String? imageStoragePath;
  final DateTime startsAt;
  final DateTime? endsAt;
  final bool isActive;

  bool get isGlobal => outletId == null;
}
