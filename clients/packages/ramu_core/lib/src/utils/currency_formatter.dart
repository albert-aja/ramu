import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static String formatMoney(
    double amount,
    String currencyCode, {
    String locale = 'id_ID',
  }) {
    final isZeroDecimal = currencyCode.toUpperCase() == 'IDR';
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: '$currencyCode ',
      decimalDigits: isZeroDecimal ? 0 : 2,
    );
    return formatter.format(amount);
  }
}
