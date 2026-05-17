import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/transaction.dart';
import '../../core/utils/analytics_calculator.dart';
import '../../core/utils/currency_formatter.dart';

class MonthlyTrendChart extends StatelessWidget {
  final List<TransactionModel> transactions;
  const MonthlyTrendChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final monthlyData = AnalyticsCalculator.monthlyData(transactions);
    final sortedMonths = monthlyData.keys.toList()..sort();

    if (sortedMonths.isEmpty) {
      return const Center(child: Text("No data for chart"));
    }

    final last12 = sortedMonths.length > 12
        ? sortedMonths.sublist(sortedMonths.length - 12)
        : sortedMonths;

    final maxValue = last12.fold<double>(0, (max, m) {
      final data = monthlyData[m]!;
      final total = (data['income'] ?? 0) + (data['expense'] ?? 0);
      return total > max ? total : max;
    });

    final incomeSpots = last12.asMap().entries.map((e) {
      return FlSpot(
        e.key.toDouble(),
        monthlyData[e.value]!['income'] ?? 0,
      );
    }).toList();

    final expenseSpots = last12.asMap().entries.map((e) {
      return FlSpot(
        e.key.toDouble(),
        monthlyData[e.value]!['expense'] ?? 0,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.5),
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= last12.length) {
                        return const SizedBox();
                      }
                      final month = last12[index];
                      final parts = month.split('-');
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          months[int.parse(parts[1]) - 1],
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        CurrencyFormatter.format(value, decimalPlaces: 0),
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: incomeSpots,
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.green.withValues(alpha: 0.1),
                  ),
                ),
                LineChartBarData(
                  spots: expenseSpots,
                  isCurved: true,
                  color: Colors.red,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.red.withValues(alpha: 0.1),
                  ),
                ),
              ],
              minY: 0,
              maxY: maxValue * 1.2,
            ),
            duration: const Duration(milliseconds: 300),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendItem(context, 'Income', Colors.green),
            const SizedBox(width: 24),
            _legendItem(context, 'Expenses', Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _legendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

const months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
