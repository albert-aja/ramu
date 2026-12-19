import '../enums/ramu_enums.dart';

class CashSessionDto {
  const CashSessionDto({
    required this.id,
    required this.outletId,
    required this.openedByStaffId,
    required this.openingFloat,
    required this.status,
    required this.openedAt,
    this.closedByStaffId,
    this.expectedCash,
    this.actualCash,
    this.variance,
    this.closedAt,
    this.notes,
  });

  factory CashSessionDto.fromJson(Map<String, dynamic> json) {
    return CashSessionDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String,
      openedByStaffId: json['openedByStaffId'] as String,
      closedByStaffId: json['closedByStaffId'] as String?,
      openingFloat: (json['openingFloat'] as num).toDouble(),
      expectedCash: (json['expectedCash'] as num?)?.toDouble(),
      actualCash: (json['actualCash'] as num?)?.toDouble(),
      variance: (json['variance'] as num?)?.toDouble(),
      status: json['status'] as String,
      openedAt: DateTime.parse(json['openedAt'] as String),
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String outletId;
  final String openedByStaffId;
  final String? closedByStaffId;
  final double openingFloat;
  final double? expectedCash;
  final double? actualCash;
  final double? variance;
  final String status;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? notes;

  bool get isOpen => status == 'open';
}

class PaymentDto {
  const PaymentDto({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amount,
    required this.status,
    this.externalRef,
  });

  factory PaymentDto.fromJson(Map<String, dynamic> json) {
    return PaymentDto(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      method: PaymentMethod.fromWire(json['method'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      externalRef: json['externalRef'] as String?,
    );
  }

  final String id;
  final String orderId;
  final PaymentMethod method;
  final double amount;
  final String status;
  final String? externalRef;
}

class PaymentLegPayload {
  const PaymentLegPayload({
    required this.method,
    required this.amount,
    this.externalRef,
  });

  final PaymentMethod method;
  final double amount;
  final String? externalRef;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'method': method.wireValue,
        'amount': amount,
        if (externalRef != null && externalRef!.trim().isNotEmpty)
          'externalRef': externalRef!.trim(),
      };
}

class LowStockAlertDto {
  const LowStockAlertDto({
    required this.inventoryItemId,
    required this.sku,
    required this.name,
    required this.qtyAfter,
    required this.reorderPoint,
  });

  factory LowStockAlertDto.fromJson(Map<String, dynamic> json) {
    return LowStockAlertDto(
      inventoryItemId: json['inventoryItemId'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      qtyAfter: (json['qtyAfter'] as num).toDouble(),
      reorderPoint: (json['reorderPoint'] as num).toDouble(),
    );
  }

  final String inventoryItemId;
  final String sku;
  final String name;
  final double qtyAfter;
  final double reorderPoint;
}

class PaymentCaptureResultDto {
  const PaymentCaptureResultDto({
    required this.orderId,
    required this.displayCode,
    required this.orderStatus,
    required this.totalPaid,
    required this.pointsEarned,
    required this.payments,
    required this.lowStockAlerts,
  });

  factory PaymentCaptureResultDto.fromJson(Map<String, dynamic> json) {
    final rawPayments = (json['payments'] as List<dynamic>?) ?? const [];
    final rawAlerts = (json['lowStockAlerts'] as List<dynamic>?) ?? const [];
    return PaymentCaptureResultDto(
      orderId: json['orderId'] as String,
      displayCode: json['displayCode'] as String,
      orderStatus: OrderStatus.fromWire(json['orderStatus'] as String),
      totalPaid: (json['totalPaid'] as num).toDouble(),
      pointsEarned: (json['pointsEarned'] as num?)?.toInt() ?? 0,
      payments: rawPayments
          .map((e) => PaymentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      lowStockAlerts: rawAlerts
          .map((e) => LowStockAlertDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String orderId;
  final String displayCode;
  final OrderStatus orderStatus;
  final double totalPaid;
  final int pointsEarned;
  final List<PaymentDto> payments;
  final List<LowStockAlertDto> lowStockAlerts;
}
