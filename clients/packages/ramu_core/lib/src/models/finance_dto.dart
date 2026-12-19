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
