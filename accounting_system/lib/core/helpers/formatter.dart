import 'package:intl/intl.dart';

class Formatter {
  Formatter._();

  static String formatCurrency(num amount) {
    return NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
