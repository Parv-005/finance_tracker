import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/date_utils.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/pdf_exporter.dart';
import '../providers/transaction_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../../models/transaction.dart';

enum SortField { date, amount }
enum SortOrder { ascending, descending }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateTimeRange? _selectedRange;
  String? _selectedCategory;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  SortField _sortField = SortField.date;
  SortOrder _sortOrder = SortOrder.descending;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (range != null) setState(() => _selectedRange = range);
  }

  void _clearAllFilters() {
    setState(() {
      _selectedRange = null;
      _selectedCategory = null;
      _searchQuery = '';
      _searchController.clear();
      _sortField = SortField.date;
      _sortOrder = SortOrder.descending;
    });
  }

  void _showExportOptions(List<TransactionModel> transactions) {
    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No transactions to export")),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Export Transactions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text("Export as CSV"),
              subtitle: const Text("Open in spreadsheet apps"),
              onTap: () {
                Navigator.pop(ctx);
                _exportCsv(transactions);
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text("Export as PDF"),
              subtitle: const Text("Formatted report document"),
              onTap: () {
                Navigator.pop(ctx);
                _exportPdf(transactions);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _exportCsv(List<TransactionModel> transactions) async {
    try {
      final path = await CsvExporter.export(transactions);
      await Share.shareXFiles([XFile(path)], text: 'Finance Tracker Report');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed: $e")),
        );
      }
    }
  }

  Future<void> _exportPdf(List<TransactionModel> transactions) async {
    try {
      final path = await PdfExporter.export(transactions);
      await Share.shareXFiles([XFile(path)], text: 'Finance Tracker Report');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed: $e")),
        );
      }
    }
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> transactions) {
    var filtered = transactions;

    // Text search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where((tx) => tx.description.toLowerCase().contains(query))
          .toList();
    }

    // Date range
    filtered = AppDateUtils.filterByDateRange(
      filtered,
      _selectedRange,
      (tx) => DateTime.parse(tx.date),
    );

    // Category
    filtered = AppDateUtils.filterByCategory(
      filtered,
      _selectedCategory,
      (tx) => tx.category,
    );

    // Sort
    filtered.sort((a, b) {
      int result;
      switch (_sortField) {
        case SortField.date:
          result = DateTime.parse(a.date).compareTo(DateTime.parse(b.date));
        case SortField.amount:
          result = a.amount.compareTo(b.amount);
      }
      return _sortOrder == SortOrder.ascending ? result : -result;
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final categories = ref.watch(categoriesProvider);
    final filtered = _applyFilters(transactions);

    final hasActiveFilters = _searchQuery.isNotEmpty ||
        _selectedRange != null ||
        _selectedCategory != null ||
        _sortField != SortField.date ||
        _sortOrder != SortOrder.descending;

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),

        // Filter row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              // Date range filter
              ActionChip(
                avatar: const Icon(Icons.date_range, size: 18),
                label: Text(
                  _selectedRange != null
                      ? '${AppDateUtils.formatDate(_selectedRange!.start, pattern: 'dd/MM')} - ${AppDateUtils.formatDate(_selectedRange!.end, pattern: 'dd/MM')}'
                      : 'Date',
                ),
                onPressed: _pickDateRange,
              ),
              // Category filter
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  hint: const Text("Category"),
                  underline: const SizedBox(),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text("All Categories"),
                    ),
                    ...categories.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedCategory = v),
                ),
              ),
              // Sort field
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: DropdownButton<SortField>(
                  value: _sortField,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: SortField.date,
                      child: Text("Sort by Date"),
                    ),
                    DropdownMenuItem(
                      value: SortField.amount,
                      child: Text("Sort by Amount"),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _sortField = v);
                  },
                ),
              ),
              // Sort order toggle
              IconButton(
                icon: Icon(
                  _sortOrder == SortOrder.ascending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                ),
                onPressed: () {
                  setState(() {
                    _sortOrder = _sortOrder == SortOrder.ascending
                        ? SortOrder.descending
                        : SortOrder.ascending;
                  });
                },
                tooltip: _sortOrder == SortOrder.ascending
                    ? 'Ascending'
                    : 'Descending',
              ),
              // Clear all
              if (hasActiveFilters)
                TextButton.icon(
                  icon: const Icon(Icons.clear_all, size: 18),
                  label: const Text("Clear"),
                  onPressed: _clearAllFilters,
                ),
              // Export
              IconButton(
                icon: const Icon(Icons.file_download),
                onPressed: () => _showExportOptions(filtered),
                tooltip: "Export",
              ),
            ],
          ),
        ),

        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Text(
                '${filtered.length} transaction${filtered.length == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),

        // Transaction list
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off,
                          size: 48,
                          color:
                              Theme.of(context).colorScheme.outlineVariant),
                      const SizedBox(height: 12),
                      const Text("No transactions found"),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final tx = filtered[i];
                    final d = DateTime.parse(tx.date);
                    final formattedDate = AppDateUtils.formatDateTime(d);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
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
                            size: 20,
                          ),
                        ),
                        title: Text(tx.description),
                        subtitle: Text(
                          '${tx.category} • $formattedDate',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Text(
                          "${tx.isIncome ? '+' : '-'} ${CurrencyFormatter.format(tx.amount)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tx.isIncome
                                ? Theme.of(context).colorScheme.tertiary
                                : Theme.of(context).colorScheme.error,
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
