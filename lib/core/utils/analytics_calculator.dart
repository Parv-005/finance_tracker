import 'package:flutter/material.dart';
import '../../models/transaction.dart';

class AnalyticsCalculator {
  AnalyticsCalculator._();

  static double totalExpenses(List<TransactionModel> transactions) {
    return transactions
        .where((tx) => !tx.isIncome)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  static double totalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((tx) => tx.isIncome)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  static double balance(List<TransactionModel> transactions) {
    return totalIncome(transactions) - totalExpenses(transactions);
  }

  static double averageSpending(List<TransactionModel> transactions) {
    final expenses = transactions.where((tx) => !tx.isIncome).toList();
    if (expenses.isEmpty) return 0;
    return totalExpenses(expenses) / expenses.length;
  }

  static String highestSpendingCategory(List<TransactionModel> transactions) {
    final Map<String, double> categoryTotals = {};
    for (final tx in transactions.where((tx) => !tx.isIncome)) {
      categoryTotals[tx.category] =
          (categoryTotals[tx.category] ?? 0) + tx.amount;
    }
    if (categoryTotals.isEmpty) return '';
    return categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  static Map<String, Map<String, double>> monthlyData(
    List<TransactionModel> transactions,
  ) {
    final Map<String, Map<String, double>> result = {};
    for (final tx in transactions) {
      final date = DateTime.parse(tx.date);
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      result.putIfAbsent(key, () => {'income': 0.0, 'expense': 0.0});
      if (tx.isIncome) {
        result[key]!['income'] =
            (result[key]!['income'] ?? 0) + tx.amount;
      } else {
        result[key]!['expense'] =
            (result[key]!['expense'] ?? 0) + tx.amount;
      }
    }
    return result;
  }

  static Map<String, double> categoryBreakdown(
    List<TransactionModel> transactions,
  ) {
    final Map<String, double> data = {};
    for (final tx in transactions.where((tx) => !tx.isIncome)) {
      data[tx.category] = (data[tx.category] ?? 0) + tx.amount;
    }
    return data;
  }

  static List<Color> categoryColorsLight = [
    const Color(0xFF1565C0),
    const Color(0xFFE53935),
    const Color(0xFF43A047),
    const Color(0xFFFF8F00),
    const Color(0xFF8E24AA),
    const Color(0xFF00ACC1),
    const Color(0xFFD81B60),
    const Color(0xFF5C6BC0),
    const Color(0xFF26A69A),
    const Color(0xFFEF5350),
    const Color(0xFF66BB6A),
    const Color(0xFFFF7043),
  ];

  static List<Color> categoryColorsDark = [
    const Color(0xFF90CAF9),
    const Color(0xFFEF9A9A),
    const Color(0xFFA5D6A7),
    const Color(0xFFFFCC80),
    const Color(0xFFCE93D8),
    const Color(0xFF80DEEA),
    const Color(0xFFF48FB1),
    const Color(0xFF9FA8DA),
    const Color(0xFF80CBC4),
    const Color(0xFFEF9A9A),
    const Color(0xFFA5D6A7),
    const Color(0xFFFFAB91),
  ];

  static Color getCategoryColor(
    String category, {
    int index = 0,
    bool isDark = false,
  }) {
    final hash = category.hashCode.abs();
    final palette = isDark ? categoryColorsDark : categoryColorsLight;
    return palette[hash % palette.length];
  }
}
