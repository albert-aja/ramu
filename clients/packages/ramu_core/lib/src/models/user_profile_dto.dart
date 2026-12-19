import '../enums/ramu_enums.dart';

class StaffProfileDto {
  const StaffProfileDto({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.payType,
    required this.payRate,
    required this.hasPin,
    required this.isActive,
    this.authUserId,
    this.outletId,
  });

  factory StaffProfileDto.fromJson(Map<String, dynamic> json) {
    return StaffProfileDto(
      id: json['id'] as String,
      authUserId: json['authUserId'] as String?,
      outletId: json['outletId'] as String?,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: StaffRole.fromWire(json['role'] as String),
      payType: json['payType'] as String,
      payRate: (json['payRate'] as num).toDouble(),
      hasPin: (json['hasPin'] as bool?) ?? false,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  final String id;
  final String? authUserId;
  final String? outletId;
  final String fullName;
  final String email;
  final StaffRole role;
  final String payType;
  final double payRate;
  final bool hasPin;
  final bool isActive;
}

class CustomerProfileDto {
  const CustomerProfileDto({
    required this.id,
    required this.fullName,
    required this.pointsBalance,
    this.authUserId,
    this.email,
    this.phone,
  });

  factory CustomerProfileDto.fromJson(Map<String, dynamic> json) {
    return CustomerProfileDto(
      id: json['id'] as String,
      authUserId: json['authUserId'] as String?,
      fullName: json['fullName'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      pointsBalance: (json['pointsBalance'] as num).toInt(),
    );
  }

  final String id;
  final String? authUserId;
  final String fullName;
  final String? email;
  final String? phone;
  final int pointsBalance;
}

class MeResponseDto {
  const MeResponseDto({
    required this.authUserId,
    required this.actorType,
    this.staff,
    this.customer,
  });

  factory MeResponseDto.fromJson(Map<String, dynamic> json) {
    final staffJson = json['staff'] as Map<String, dynamic>?;
    final customerJson = json['customer'] as Map<String, dynamic>?;
    return MeResponseDto(
      authUserId: json['authUserId'] as String,
      actorType: json['actorType'] as String,
      staff: staffJson != null ? StaffProfileDto.fromJson(staffJson) : null,
      customer: customerJson != null
          ? CustomerProfileDto.fromJson(customerJson)
          : null,
    );
  }

  final String authUserId;
  final String actorType;
  final StaffProfileDto? staff;
  final CustomerProfileDto? customer;

  bool get isStaff => actorType == 'staff' && staff != null;
  bool get isCustomer => actorType == 'customer' && customer != null;
}

class DevTokenResponseDto {
  const DevTokenResponseDto({
    required this.accessToken,
    required this.actorType,
    required this.email,
  });

  factory DevTokenResponseDto.fromJson(Map<String, dynamic> json) {
    return DevTokenResponseDto(
      accessToken: json['accessToken'] as String,
      actorType: json['actorType'] as String,
      email: json['email'] as String,
    );
  }

  final String accessToken;
  final String actorType;
  final String email;
}
