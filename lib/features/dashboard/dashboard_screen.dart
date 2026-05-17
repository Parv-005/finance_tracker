import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../models/transaction.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../transactions/widgets/transaction_form.dart';
import '../transactions/providers/transaction_provider.dart';
import '../categories/providers/category_provider.dart';
import '../../shared/widgets/pie_chart_widget.dart';
import '../../shared/widgets/monthly_trend_chart.dart';
import '../../core/utils/analytics_calculator.dart';
import '../../core/services/notification_service.dart';
import '../budget/providers/budget_provider.dart';
import 'widgets/balance_card.dart';
import '../transactions/screens/history_screen.dart';
import '../categories/categories_screen.dart';
import '../budget/budget_screen.dart';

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

      if (!tx.isIncome) {
        _checkBudgetWarning(tx.category);
      }
    }
    setState(() => _showFabOptions = false);
  }

  void _checkBudgetWarning(String category) {
    final statuses = ref.read(budgetStatusProvider);
    final matched = statuses.values.where(
      (s) => s.budget.category == category && s.isWarning,
    );
    for (final status in matched) {
      NotificationService().showBudgetWarning(
        category: status.budget.category,
        spent: status.spent,
        limit: status.budget.monthlyLimit,
        percentage: status.percentage,
      );
    }
  }

  void _showThemeSelector() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            final icon = switch (mode) {
              ThemeMode.system => Icons.brightness_auto,
              ThemeMode.light => Icons.light_mode,
              ThemeMode.dark => Icons.dark_mode,
            };
            final label = switch (mode) {
              ThemeMode.system => 'System',
              ThemeMode.light => 'Light',
              ThemeMode.dark => 'Dark',
            };
            return ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(mode);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              Navigator.pop(ctx);
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SettingsSheet(),
    );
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
          const SizedBox(height: 16),
          BalanceCard(
            balance: CurrencyFormatter.format(balance),
            income: CurrencyFormatter.format(totalIncomeFiltered),
            expense: CurrencyFormatter.format(totalExpenseFiltered),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _analyticsCard(
                context,
                'Total Income',
                CurrencyFormatter.format(totalIncomeFiltered),
                Icons.arrow_upward,
                Theme.of(context).colorScheme.tertiary,
              ),
              const SizedBox(width: 12),
              _analyticsCard(
                context,
                'Total Expenses',
                CurrencyFormatter.format(totalExpenseFiltered),
                Icons.arrow_downward,
                Theme.of(context).colorScheme.error,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filteredTx.isNotEmpty)
            Row(
              children: [
                _analyticsCard(
                  context,
                  'Avg. Expense',
                  CurrencyFormatter.format(
                    AnalyticsCalculator.averageSpending(filteredTx),
                  ),
                  Icons.trending_up,
                  Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                _analyticsCard(
                  context,
                  'Top Category',
                  AnalyticsCalculator.highestSpendingCategory(filteredTx),
                  Icons.star,
                  Theme.of(context).colorScheme.tertiary,
                ),
              ],
            ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["All", "Today", "This Week", "This Month"].map((f) {
                final isSelected = _quickFilter == f ||
                    (f == "All" && _quickFilter == null);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _quickFilter = f == "All" ? null : f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Expense Breakdown",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          PieChartWidget(transactions: filteredTx),
          const SizedBox(height: 24),
          Text(
            "Monthly Trend",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          MonthlyTrendChart(transactions: filteredTx),
          const SizedBox(height: 24),
          Text(
            "Categorywise Total Expense",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (categoryTotals.isEmpty)
            const Center(child: Text("No expenses yet"))
          else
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
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(e.key,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(CurrencyFormatter.format(e.value)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            "Recent Transactions",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (filteredTx.isEmpty)
            const Center(child: Text("No transactions yet"))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredTx.length > 5 ? 5 : filteredTx.length,
              itemBuilder: (_, i) {
                final tx = filteredTx[filteredTx.length - 1 - i];
                final d = DateTime.parse(tx.date);
                final formattedDate = DateFormat('dd MMM yyyy').format(d);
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
                      formattedDate,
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
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _analyticsCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
              : Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Theme.of(context).brightness == Brightness.dark
              ? Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) return _buildDashboard();
    if (_selectedIndex == 1) return const HistoryScreen();
    if (_selectedIndex == 2) return const CategoriesScreen();
    return const BudgetScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Finance Tracker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: _showThemeSelector,
            tooltip: "Theme",
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: "Settings",
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutConfirm,
            tooltip: "Logout",
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: "History",
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: "Categories",
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: "Budget",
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
                      backgroundColor:
                          Theme.of(context).colorScheme.tertiaryContainer,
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
                      backgroundColor:
                          Theme.of(context).colorScheme.errorContainer,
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

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet();

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  bool _dailyReminder = false;
  bool _budgetWarning = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService();
    final daily = await service.isDailyReminderEnabled;
    final budget = await service.isBudgetWarningEnabled;
    final time = await service.dailyReminderTime;
    if (mounted) {
      setState(() {
        _dailyReminder = daily;
        _budgetWarning = budget;
        _reminderTime = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Settings",
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text("Daily Reminder"),
              subtitle: const Text("Get reminded to track expenses"),
              value: _dailyReminder,
              onChanged: (v) async {
                setState(() => _dailyReminder = v);
                await NotificationService().setDailyReminderEnabled(v);
              },
            ),
            if (_dailyReminder)
              ListTile(
                title: const Text("Reminder Time"),
                subtitle: Text(_reminderTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime,
                  );
                  if (picked != null) {
                    setState(() => _reminderTime = picked);
                    await NotificationService()
                        .setDailyReminderTime(picked);
                  }
                },
              ),
            const Divider(),
            SwitchListTile(
              title: const Text("Budget Warnings"),
              subtitle: const Text(
                  "Notify when spending nears budget limit"),
              value: _budgetWarning,
              onChanged: (v) async {
                setState(() => _budgetWarning = v);
                await NotificationService()
                    .setBudgetWarningEnabled(v);
              },
            ),
          ],
        ),
      ),
    );
  }
}
