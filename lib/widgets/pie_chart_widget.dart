import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';

class PieChartWidget extends StatelessWidget {
  final List<TransactionModel> transactions;
  const PieChartWidget({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final expenseTxs = transactions.where((t) => !t.isIncome).toList();
    final Map<String, double> data = {};
    for (var tx in expenseTxs) {
      data[tx.category] = (data[tx.category] ?? 0) + tx.amount;
    }

    final sections = data.entries.map((e) {
      return PieChartSectionData(title: e.key, value: e.value, radius: 80);
    }).toList();

    if (sections.isEmpty) {
      return const Text("No expenses yet");
    }

    return SizedBox(
      height: 250,
      child: PieChart(
        PieChartData(
          sections: sections,
          sectionsSpace: 2,
          centerSpaceRadius: 40,

          pieTouchData: PieTouchData(enabled: true),
        ),
        duration: const Duration(milliseconds: 800), // animation duration
        curve: Curves.easeInOut,
      ),
    );
  }
}
