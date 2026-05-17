import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../models/transaction.dart';
import 'analytics_calculator.dart';

class CsvExporter {
  CsvExporter._();

  static Future<String> export(List<TransactionModel> transactions) async {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('Finance Tracker - Transaction Report');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln();

    // Summary
    final totalIncome = AnalyticsCalculator.totalIncome(transactions);
    final totalExpense = AnalyticsCalculator.totalExpenses(transactions);
    final bal = AnalyticsCalculator.balance(transactions);
    buffer.writeln('Total Income, $totalIncome');
    buffer.writeln('Total Expenses, $totalExpense');
    buffer.writeln('Balance, $bal');
    buffer.writeln();

    // Column headers
    buffer.writeln('Date,Description,Category,Amount,Type');

    // Data rows
    for (final tx in transactions) {
      final date = tx.date.substring(0, 10);
      final desc = _escapeCsv(tx.description);
      final cat = _escapeCsv(tx.category);
      final type = tx.isIncome ? 'Income' : 'Expense';
      buffer.writeln('$date,$desc,$cat,${tx.amount},$type');
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/finance_tracker_report.csv');
    await file.writeAsString(buffer.toString());
    return file.path;
  }

  static String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
