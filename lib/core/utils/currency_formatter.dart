import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _inr = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 0);
  static String inr(num value) => _inr.format(value);
}


