import 'package:intl/intl.dart';

/// Formatter for Indian Rupee currency (₹)
class CurrencyFormatter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Format as integer amount (e.g. ₹36,000)
  static String format(num amount) {
    return _currencyFormat.format(amount);
  }

  /// Format with decimals (e.g. ₹1,299.50)
  static String formatWithDecimals(num amount) {
    return _decimalFormat.format(amount);
  }

  /// Format per hour (e.g. ₹99/hr)
  static String formatPerHour(num rate) {
    return '₹${rate.toInt()}/hr';
  }

  /// Format per day (e.g. ₹1,800/day)
  static String formatPerDay(num rate) {
    return '₹${NumberFormat('#,##,###').format(rate.toInt())}/day';
  }
}
