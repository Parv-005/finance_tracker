import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/core/utils/analytics_calculator.dart';
import 'package:finance_tracker/models/transaction.dart';

void main() {
  final transactions = [
    TransactionModel(
      description: 'Salary',
      amount: 50000,
      category: 'Income',
      isIncome: true,
      date: '2024-01-15 10:00:00.000',
    ),
    TransactionModel(
      description: 'Groceries',
      amount: 5000,
      category: 'Food',
      isIncome: false,
      date: '2024-01-16 14:00:00.000',
    ),
    TransactionModel(
      description: 'Bus pass',
      amount: 2000,
      category: 'Transport',
      isIncome: false,
      date: '2024-01-17 08:00:00.000',
    ),
    TransactionModel(
      description: 'Restaurant',
      amount: 3000,
      category: 'Food',
      isIncome: false,
      date: '2024-02-01 20:00:00.000',
    ),
  ];

  test('totalIncome calculates correctly', () {
    expect(AnalyticsCalculator.totalIncome(transactions), 50000);
  });

  test('totalExpenses calculates correctly', () {
    expect(AnalyticsCalculator.totalExpenses(transactions), 10000);
  });

  test('balance calculates correctly', () {
    expect(AnalyticsCalculator.balance(transactions), 40000);
  });

  test('averageSpending calculates correctly', () {
    expect(AnalyticsCalculator.averageSpending(transactions),
        closeTo(3333.33, 0.01));
  });

  test('highestSpendingCategory returns correct category', () {
    expect(AnalyticsCalculator.highestSpendingCategory(transactions), 'Food');
  });

  test('monthlyData groups transactions by month', () {
    final data = AnalyticsCalculator.monthlyData(transactions);
    expect(data.keys, contains('2024-01'));
    expect(data.keys, contains('2024-02'));
    expect(data['2024-01']!['income'], 50000);
    expect(data['2024-01']!['expense'], 7000);
    expect(data['2024-02']!['expense'], 3000);
  });

  test('categoryBreakdown aggregates expense categories', () {
    final breakdown = AnalyticsCalculator.categoryBreakdown(transactions);
    expect(breakdown['Food'], 8000);
    expect(breakdown['Transport'], 2000);
  });

  test('averageSpending with empty list returns 0', () {
    expect(AnalyticsCalculator.averageSpending([]), 0);
  });

  test('highestSpendingCategory with empty list returns empty string', () {
    expect(AnalyticsCalculator.highestSpendingCategory([]), '');
  });
}
