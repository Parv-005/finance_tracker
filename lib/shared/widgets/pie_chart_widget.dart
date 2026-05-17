import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/transaction.dart';
import '../../core/utils/analytics_calculator.dart';
import '../../core/utils/currency_formatter.dart';

class PieChartWidget extends StatefulWidget {
  final List<TransactionModel> transactions;
  const PieChartWidget({super.key, required this.transactions});

  @override
  State<PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<PieChartWidget> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final data = AnalyticsCalculator.categoryBreakdown(widget.transactions);
    final total = data.values.fold(0.0, (a, b) => a + b);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (data.isEmpty) {
      return const Center(child: Text("No expenses yet"));
    }

    final entries = data.entries.toList();
    final sections = entries.asMap().entries.map((e) {
      final isTouched = e.key == _touchedIndex;
      final color = AnalyticsCalculator.getCategoryColor(
        e.value.key,
        index: e.key,
        isDark: isDark,
      );
      return PieChartSectionData(
        title: isTouched
            ? '${(e.value.value / total * 100).toStringAsFixed(1)}%'
            : '',
        value: e.value.value,
        radius: isTouched ? 90 : 80,
        color: color,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  pieTouchData: PieTouchData(
                    enabled: true,
                    touchCallback: (event, pieTouchResponse) {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        setState(() => _touchedIndex = -1);
                        return;
                      }
                      setState(() {
                        _touchedIndex = pieTouchResponse
                            .touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              Text(
                CurrencyFormatter.format(total),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: entries.asMap().entries.map((e) {
            final color = AnalyticsCalculator.getCategoryColor(
              e.value.key,
              index: e.key,
              isDark: isDark,
            );
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${e.value.key} (${CurrencyFormatter.format(e.value.value)})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
