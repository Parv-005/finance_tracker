import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/core/utils/currency_formatter.dart';

void main() {
  test('format adds currency symbol', () {
    expect(CurrencyFormatter.format(1000), '₹1000.00');
  });

  test('format with custom decimal places', () {
    expect(CurrencyFormatter.format(1000, decimalPlaces: 0), '₹1000');
  });

  test('format handles zero', () {
    expect(CurrencyFormatter.format(0), '₹0.00');
  });

  test('format handles decimal values', () {
    expect(CurrencyFormatter.format(99.99), '₹99.99');
  });

  test('formatSigned uses + for positive', () {
    expect(CurrencyFormatter.formatSigned(500), '+ ₹500.00');
  });

  test('formatSigned uses - for negative', () {
    expect(CurrencyFormatter.formatSigned(-500), '- ₹500.00');
  });
}
