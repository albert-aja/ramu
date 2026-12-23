class FinanceLedgerEntryDto {
  const FinanceLedgerEntryDto({
    required this.id,
    required this.outletId,
    required this.entryType,
    required this.category,
    required this.amount,
    required this.currencyCode,
    required this.entryDate,
    required this.createdAt,
    this.description,
    this.referenceType,
    this.referenceId,
  });

  factory FinanceLedgerEntryDto.fromJson(Map<String, dynamic> json) {
    return FinanceLedgerEntryDto(
      id: json['id'] as String,
      outletId: json['outletId'] as String,
      entryType: json['entryType'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      entryDate: json['entryDate'] as String,
      description: json['description'] as String?,
      referenceType: json['referenceType'] as String?,
      referenceId: json['referenceId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String outletId;
  final String entryType;
  final String category;
  final double amount;
  final String currencyCode;
  final String entryDate;
  final String? description;
  final String? referenceType;
  final String? referenceId;
  final DateTime createdAt;

  bool get isIncome => entryType == 'income';
}

class PnlCategoryRowDto {
  const PnlCategoryRowDto({
    required this.entryType,
    required this.category,
    required this.totalAmount,
  });

  factory PnlCategoryRowDto.fromJson(Map<String, dynamic> json) {
    return PnlCategoryRowDto(
      entryType: json['entryType'] as String,
      category: json['category'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  final String entryType;
  final String category;
  final double totalAmount;
}

class PnlSummaryDto {
  const PnlSummaryDto({
    required this.fromDate,
    required this.toDate,
    required this.totalIncome,
    required this.totalExpense,
    required this.netProfit,
    required this.breakdown,
    this.outletId,
  });

  factory PnlSummaryDto.fromJson(Map<String, dynamic> json) {
    final rawRows = (json['breakdown'] as List<dynamic>?) ?? const <dynamic>[];
    return PnlSummaryDto(
      outletId: json['outletId'] as String?,
      fromDate: json['fromDate'] as String,
      toDate: json['toDate'] as String,
      totalIncome: (json['totalIncome'] as num).toDouble(),
      totalExpense: (json['totalExpense'] as num).toDouble(),
      netProfit: (json['netProfit'] as num).toDouble(),
      breakdown: rawRows
          .map((e) => PnlCategoryRowDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String? outletId;
  final String fromDate;
  final String toDate;
  final double totalIncome;
  final double totalExpense;
  final double netProfit;
  final List<PnlCategoryRowDto> breakdown;
}

class HourlySalesDto {
  const HourlySalesDto({
    required this.dayOfWeek,
    required this.hour,
    required this.orderCount,
    required this.salesAmount,
  });

  factory HourlySalesDto.fromJson(Map<String, dynamic> json) {
    return HourlySalesDto(
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      hour: (json['hour'] as num).toInt(),
      orderCount: (json['orderCount'] as num).toInt(),
      salesAmount: (json['salesAmount'] as num).toDouble(),
    );
  }

  /// ISO weekday, 1 = Monday.
  final int dayOfWeek;
  final int hour;
  final int orderCount;
  final double salesAmount;
}

class TopItemDto {
  const TopItemDto({
    required this.menuItemId,
    required this.itemName,
    required this.qtySold,
    required this.salesAmount,
  });

  factory TopItemDto.fromJson(Map<String, dynamic> json) {
    return TopItemDto(
      menuItemId: json['menuItemId'] as String,
      itemName: json['itemName'] as String,
      qtySold: (json['qtySold'] as num).toInt(),
      salesAmount: (json['salesAmount'] as num).toDouble(),
    );
  }

  final String menuItemId;
  final String itemName;
  final int qtySold;
  final double salesAmount;
}

class StaffPerformanceDto {
  const StaffPerformanceDto({
    required this.staffId,
    required this.fullName,
    required this.orderCount,
    required this.salesAmount,
    required this.hoursWorked,
    required this.salesPerHour,
  });

  factory StaffPerformanceDto.fromJson(Map<String, dynamic> json) {
    return StaffPerformanceDto(
      staffId: json['staffId'] as String,
      fullName: json['fullName'] as String,
      orderCount: (json['orderCount'] as num).toInt(),
      salesAmount: (json['salesAmount'] as num).toDouble(),
      hoursWorked: (json['hoursWorked'] as num).toDouble(),
      salesPerHour: (json['salesPerHour'] as num).toDouble(),
    );
  }

  final String staffId;
  final String fullName;
  final int orderCount;
  final double salesAmount;
  final double hoursWorked;
  final double salesPerHour;
}

class PerformanceDto {
  const PerformanceDto({
    required this.hourly,
    required this.topItems,
    required this.staff,
  });

  factory PerformanceDto.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => parse(e as Map<String, dynamic>))
            .toList();
    return PerformanceDto(
      hourly: list('hourly', HourlySalesDto.fromJson),
      topItems: list('topItems', TopItemDto.fromJson),
      staff: list('staff', StaffPerformanceDto.fromJson),
    );
  }

  final List<HourlySalesDto> hourly;
  final List<TopItemDto> topItems;
  final List<StaffPerformanceDto> staff;
}
