import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import 'package:intl/intl.dart';


class HistoryScreen extends StatefulWidget {
  final List<TransactionModel> transactions;
  final List<String> categories;

  const HistoryScreen({super.key, required this.transactions, required this.categories});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTimeRange? selectedRange;
  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    var filtered = widget.transactions;

    if (selectedRange != null) {
      filtered = filtered.where((t) {
        final d = DateTime.parse(t.date);
        return d.isAfter(selectedRange!.start.subtract(const Duration(days: 1))) &&
               d.isBefore(selectedRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    if (selectedCategory != null) {
      filtered = filtered.where((t) => t.category == selectedCategory).toList();
    }

    return Column(
      children: [
        Row(
          children: [
            TextButton(
              child: const Text("Pick Date Range"),
              onPressed: () async {
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (range != null) setState(() => selectedRange = range);
              },
            ),
            DropdownButton<String>(
              hint: const Text("Select Category"),
              value: selectedCategory,
              items: widget.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => selectedCategory = v),
            ),
          ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final tx = filtered[i];
              final d = DateTime.parse(tx.date);
              final formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(d);
              return ListTile(
                title: Text(tx.description),
                subtitle: Text(formattedDate),
                trailing: Text("${tx.isIncome ? '+' : '-'} ₹${tx.amount}"),
                
              );
            },
          ),
        )
      ],
    );
  }
}
