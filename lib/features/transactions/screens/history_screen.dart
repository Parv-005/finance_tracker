import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/transaction_provider.dart';
import '../../categories/providers/category_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateTimeRange? _selectedRange;
  String? _selectedCategory;

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (range != null) setState(() => _selectedRange = range);
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final categories = ref.watch(categoriesProvider);

    var filtered = transactions;
    filtered = AppDateUtils.filterByDateRange(
      filtered,
      _selectedRange,
      (tx) => DateTime.parse(tx.date),
    );
    filtered = AppDateUtils.filterByCategory(
      filtered,
      _selectedCategory,
      (tx) => tx.category,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text(
                  _selectedRange != null
                      ? '${AppDateUtils.formatDate(_selectedRange!.start)} - ${AppDateUtils.formatDate(_selectedRange!.end)}'
                      : 'Pick Date Range',
                ),
                onPressed: _pickDateRange,
              ),
              if (_selectedRange != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _selectedRange = null),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<String>(
                  hint: const Text("Category"),
                  value: _selectedCategory,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All'),
                    ),
                    ...categories.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedCategory = v),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text("No transactions found"))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final tx = filtered[i];
                    final d = DateTime.parse(tx.date);
                    final formattedDate = AppDateUtils.formatDateTime(d);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: tx.isIncome
                              ? Theme.of(context).colorScheme.tertiaryContainer
                              : Theme.of(context).colorScheme.errorContainer,
                          child: Icon(
                            tx.isIncome
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: tx.isIncome
                                ? Theme.of(context).colorScheme.tertiary
                                : Theme.of(context).colorScheme.error,
                          ),
                        ),
                        title: Text(tx.description),
                        subtitle: Text(formattedDate),
                        trailing: Text(
                          "${tx.isIncome ? '+' : '-'} ${CurrencyFormatter.format(tx.amount)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tx.isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
