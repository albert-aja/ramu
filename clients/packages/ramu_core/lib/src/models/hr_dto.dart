class StaffShiftDto {
  const StaffShiftDto({
    required this.id,
    required this.staffId,
    required this.outletId,
    required this.scheduledStart,
    required this.scheduledEnd,
    required this.status,
    this.actualClockIn,
    this.actualClockOut,
    this.notes,
  });

  factory StaffShiftDto.fromJson(Map<String, dynamic> json) {
    return StaffShiftDto(
      id: json['id'] as String,
      staffId: json['staffId'] as String,
      outletId: json['outletId'] as String,
      scheduledStart: DateTime.parse(json['scheduledStart'] as String),
      scheduledEnd: DateTime.parse(json['scheduledEnd'] as String),
      actualClockIn: json['actualClockIn'] != null
          ? DateTime.parse(json['actualClockIn'] as String)
          : null,
      actualClockOut: json['actualClockOut'] != null
          ? DateTime.parse(json['actualClockOut'] as String)
          : null,
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String staffId;
  final String outletId;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final DateTime? actualClockIn;
  final DateTime? actualClockOut;
  final String status;
  final String? notes;
}
