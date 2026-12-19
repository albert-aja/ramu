class ReservationDto {
  const ReservationDto({
    required this.id,
    required this.outletId,
    required this.guestName,
    required this.partySize,
    required this.reservedFor,
    required this.status,
    required this.createdAt,
    this.customerId,
    this.diningTableId,
    this.guestPhone,
    this.notes,
  });

  factory ReservationDto.fromJson(Map<String, dynamic> json) {
    return ReservationDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String,
      customerId: json['customerId'] as String?,
      diningTableId: json['diningTableId'] as String?,
      guestName: json['guestName'] as String,
      guestPhone: json['guestPhone'] as String?,
      partySize: (json['partySize'] as num).toInt(),
      reservedFor: DateTime.parse(json['reservedFor'] as String),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String outletId;
  final String? customerId;
  final String? diningTableId;
  final String guestName;
  final String? guestPhone;
  final int partySize;
  final DateTime reservedFor;
  final String status;
  final String? notes;
  final DateTime createdAt;
}

class CreateReservationPayload {
  const CreateReservationPayload({
    required this.outletId,
    required this.guestName,
    required this.partySize,
    required this.reservedFor,
    this.diningTableId,
    this.guestPhone,
    this.notes,
  });

  final String outletId;
  final String? diningTableId;
  final String guestName;
  final String? guestPhone;
  final int partySize;
  final DateTime reservedFor;
  final String? notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'outletId': outletId,
        if (diningTableId != null) 'diningTableId': diningTableId,
        'guestName': guestName.trim(),
        if (guestPhone != null && guestPhone!.trim().isNotEmpty)
          'guestPhone': guestPhone!.trim(),
        'partySize': partySize,
        'reservedFor': reservedFor.toUtc().toIso8601String(),
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}
