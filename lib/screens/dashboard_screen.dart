import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import '../widgets/transaction_form.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/transaction_card_widget.dart';
import 'history_screen.dart';
import 'categories_screen.dart';

import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final storage = StorageService();
  List<TransactionModel> transactions = [];
  List<String> categories = [];

  int _selectedIndex = 0;
  bool _showFabOptions = false;

  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {
    final txs = await storage.loadTransactions();
    final cats = await storage.loadCategories();
    setState(() {
      transactions = txs;
      categories = cats;
    });
  }

  void addTransaction(TransactionModel tx) {
    setState(() {
      transactions.add(tx);
    });
    storage.saveTransactions(transactions);
  }

  void _addTransaction(bool isIncome) async {
    final tx = await showDialog<TransactionModel>(
      context: context,
      builder: (_) => TransactionForm(categories: categories),
    );
    if (tx != null) {
      tx.isIncome = isIncome;
      setState(() {
        transactions.add(tx);
        _showFabOptions = false;
      });
      storage.saveTransactions(transactions);
    } else {
      setState(() => _showFabOptions = false);
    }
  }

  Widget _buildDashboard() {
    DateTime now = DateTime.now();
    List<TransactionModel> filteredTx = transactions;
    if (_quickFilter != null) {
      if (_quickFilter == "Today") {
        filteredTx = transactions
            .where(
              (t) =>
                  DateTime.parse(t.date).day == now.day &&
                  DateTime.parse(t.date).month == now.month &&
                  DateTime.parse(t.date).year == now.year,
            )
            .toList();
      } else if (_quickFilter == "This Week") {
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 6));
        filteredTx = transactions.where((t) {
          final d = DateTime.parse(t.date);
          return d.isAfter(weekStart.subtract(const Duration(days: 1))) &&
              d.isBefore(weekEnd.add(const Duration(days: 1)));
        }).toList();
      } else if (_quickFilter == "This Month") {
        filteredTx = transactions
            .where(
              (t) =>
                  DateTime.parse(t.date).month == now.month &&
                  DateTime.parse(t.date).year == now.year,
            )
            .toList();
      }
    }

    final totalIncomeFiltered = filteredTx
        .where((t) => t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);
    final totalExpenseFiltered = filteredTx
        .where((t) => !t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);

    final totalIncome = transactions
        .where((t) => t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);
    final totalExpense = transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (a, b) => a + b.amount);

    final balance = totalIncome - totalExpense;

    Map<String, double> categoryTotals = {};
    for (var tx in filteredTx.where((t) => !t.isIncome)) {
      categoryTotals[tx.category] =
          (categoryTotals[tx.category] ?? 0) + tx.amount;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hello, ${widget.username} 👋",
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Divider(),

          // TweenAnimationBuilder<double>(
          //   tween: Tween(begin: 0, end: totalIncome),
          //   duration: const Duration(seconds: 1),
          //   builder: (context, value, child) {
          //     return RichText(
          //       text: TextSpan(
          //         style: const TextStyle(
          //           fontSize: 24,
          //           fontWeight: FontWeight.bold,
          //           color: Colors.black,
          //         ),
          //         text: 'Income: ',
          //         children: <TextSpan>[
          //           TextSpan(
          //             text: '₹${value.toStringAsFixed(0)}',
          //             style: TextStyle(
          //               fontWeight: FontWeight.bold,
          //               color: Colors.green,
          //             ),
          //           ),
          //         ],
          //       ),
          //     );
          //   },
          // ),

          // TweenAnimationBuilder<double>(
          //   tween: Tween(begin: 0, end: totalExpense),
          //   duration: const Duration(seconds: 1),
          //   builder: (context, value, child) {
          //     return RichText(
          //       text: TextSpan(
          //         style: const TextStyle(
          //           fontSize: 24,
          //           fontWeight: FontWeight.bold,
          //           color: Colors.black,
          //         ),
          //         text: 'Expense: ',
          //         children: <TextSpan>[
          //           TextSpan(
          //             text: '₹${value.toStringAsFixed(0)}',
          //             style: TextStyle(
          //               fontWeight: FontWeight.bold,
          //               color: Colors.red,
          //             ),
          //           ),
          //         ],
          //       ),
          //     );
          //   },
          // ),

          // TweenAnimationBuilder<double>(
          //   tween: Tween(begin: 0, end: balance),
          //   duration: const Duration(seconds: 1),
          //   builder: (context, value, child) {
          //     return RichText(
          //       text: TextSpan(
          //         style: const TextStyle(
          //           fontSize: 24,
          //           fontWeight: FontWeight.bold,
          //           color: Colors.black,
          //         ),
          //         text: 'Balance: ',
          //         children: <TextSpan>[
          //           TextSpan(
          //             text: '₹${value.toStringAsFixed(0)}',
          //             style: TextStyle(
          //               fontWeight: FontWeight.bold,
          //               color: Colors.black,
          //             ),
          //           ),
          //         ],
          //       ),
          //     );
          //   },
          // ),
          BalanceCard(
            balance: balance.toString(),
            income: totalIncomeFiltered.toString(),
            expense: totalExpenseFiltered.toString(),
          ),
          const Divider(),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ["Today", "This Week", "This Month"].map((f) {
              final isSelected = _quickFilter == f;
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                  foregroundColor: isSelected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                child: Text(f),
                onPressed: () {
                  setState(() => _quickFilter = f);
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
                return AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    width: 120,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text("₹${e.value.toStringAsFixed(2)}"),
                      ],
                    ),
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
              return AnimatedOpacity(
                opacity: 1,
                duration: Duration(milliseconds: 500 + i * 100),
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      tx.isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: tx.isIncome ? Theme.of(context).colorScheme.tertiary : Theme.of(context).colorScheme.error,
                    ),
                    title: Text(tx.description),
                    subtitle: Text(formattedDate),
                    trailing: Text("${tx.isIncome ? '+' : '-'} ₹${tx.amount}"),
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

  String? _quickFilter;

  Widget _buildBody() {
    if (_selectedIndex == 0) return _buildDashboard();
    if (_selectedIndex == 1) {
      return HistoryScreen(transactions: transactions, categories: categories);
    }
    return CategoriesScreen(
      categories: categories,
      storage: storage,
      onUpdate: (newCats) {
        setState(() => categories = newCats);
      },
    );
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
