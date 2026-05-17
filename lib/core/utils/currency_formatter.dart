import '../constants/app_constants.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount, {int decimalPlaces = 2}) {
    return '${AppConstants.currencySymbol}${amount.toStringAsFixed(decimalPlaces)}';
  }

  static String formatSigned(double amount, {int decimalPlaces = 2}) {
    final sign = amount >= 0 ? '+' : '-';
    return '$sign ${AppConstants.currencySymbol}${amount.abs().toStringAsFixed(decimalPlaces)}';
  }
}
