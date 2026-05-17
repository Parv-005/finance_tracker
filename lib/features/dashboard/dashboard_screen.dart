import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/transaction.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../transactions/widgets/transaction_form.dart';
import '../transactions/providers/transaction_provider.dart';
import '../categories/providers/category_provider.dart';
import '../../shared/widgets/pie_chart_widget.dart';
import 'widgets/balance_card.dart';
import '../transactions/screens/history_screen.dart';
import '../categories/categories_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final String username;
  const DashboardScreen({super.key, required this.username});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;
  bool _showFabOptions = false;
  String? _quickFilter;

  void _addTransaction(bool isIncome) async {
    final categories = ref.read(categoriesProvider);
    final tx = await showDialog<TransactionModel>(
      context: context,
      builder: (_) => TransactionForm(categories: categories),
    );
    if (tx != null) {
      tx.isIncome = isIncome;
      ref.read(transactionsProvider.notifier).addTransaction(tx);
    }
    setState(() => _showFabOptions = false);
  }

  Widget _buildDashboard() {
    final transactions = ref.watch(transactionsProvider);

    final filteredTx = AppDateUtils.filterByQuickFilter(
      transactions,
      _quickFilter,
      (tx) => DateTime.parse(tx.date),
    );

    final totalIncomeFiltered = filteredTx
        .where((t) => t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);
    final totalExpenseFiltered = filteredTx
        .where((t) => !t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);

    final notifier = ref.read(transactionsProvider.notifier);
    final balance = notifier.balance;

    final categoryTotals = notifier.getCategoryTotals(transactions: filteredTx);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hello, ${widget.username} 👋",
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Divider(),
          BalanceCard(
            balance: CurrencyFormatter.format(balance),
            income: CurrencyFormatter.format(totalIncomeFiltered),
            expense: CurrencyFormatter.format(totalExpenseFiltered),
          ),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ["All", "Today", "This Week", "This Month"].map((f) {
              final isSelected = _quickFilter == f || (f == "All" && _quickFilter == null);
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  foregroundColor: isSelected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                child: Text(f),
                onPressed: () {
                  setState(() => _quickFilter = f == "All" ? null : f);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            "Expense Breakdown",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          PieChartWidget(transactions: filteredTx),
          const SizedBox(height: 20),
          const Text(
            "Categorywise Total Expense",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categoryTotals.entries.map((e) {
                return Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(e.key,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(CurrencyFormatter.format(e.value)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Recent Transactions",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredTx.length > 5 ? 5 : filteredTx.length,
            itemBuilder: (_, i) {
              final tx = filteredTx[filteredTx.length - 1 - i];
              final d = DateTime.parse(tx.date);
              final formattedDate = DateFormat('dd MMM yyyy').format(d);
              return Card(
                child: ListTile(
                  leading: Icon(
                    tx.isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                    color: tx.isIncome
                        ? Theme.of(context).colorScheme.tertiary
                        : Theme.of(context).colorScheme.error,
                  ),
                  title: Text(tx.description),
                  subtitle: Text(formattedDate),
                  trailing: Text(
                    "${tx.isIncome ? '+' : '-'} ${CurrencyFormatter.format(tx.amount)}",
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) return _buildDashboard();
    if (_selectedIndex == 1) return const HistoryScreen();
    return const CategoriesScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Finance Tracker")),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: "Categories",
          ),
        ],
      ),
      floatingActionButton: Stack(
        children: [
          if (_showFabOptions)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showFabOptions = false),
                child: Container(color: Colors.black.withValues(alpha: 0.3)),
              ),
            ),
          Positioned(
            bottom: 80,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_showFabOptions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingActionButton.extended(
                      heroTag: "income",
                      icon: const Icon(Icons.arrow_upward),
                      label: const Text("Add Income"),
                      backgroundColor: const Color.fromARGB(255, 114, 255, 119),
                      onPressed: () => _addTransaction(true),
                    ),
                  ),
                if (_showFabOptions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingActionButton.extended(
                      heroTag: "expense",
                      icon: const Icon(Icons.arrow_downward),
                      label: const Text("Add Expense"),
                      backgroundColor: const Color.fromARGB(255, 255, 114, 127),
                      onPressed: () => _addTransaction(false),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: "main",
              child: Icon(_showFabOptions ? Icons.close : Icons.add),
              onPressed: () =>
                  setState(() => _showFabOptions = !_showFabOptions),
            ),
          ),
        ],
      ),
    );
  }
}
