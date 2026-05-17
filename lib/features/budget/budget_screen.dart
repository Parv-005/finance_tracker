import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/currency_formatter.dart';
import 'providers/budget_provider.dart';
import 'budget_form.dart';
import '../../models/budget.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  void _showAddForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const BudgetForm(),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Budget"),
        content: const Text("Are you sure you want to delete this budget?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              ref.read(budgetProvider.notifier).deleteBudget(id);
              Navigator.pop(ctx);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetProvider);
    final statuses = ref.watch(budgetStatusProvider);

    if (budgets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance,
                size: 64,
                color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 16),
            const Text("No budgets yet"),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add Budget"),
              onPressed: _showAddForm,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: budgets.length,
            itemBuilder: (_, i) {
              final budget = budgets[i];
              final status = statuses[budget.id];
              return _BudgetCard(
                budget: budget,
                status: status,
                onDelete: () => _confirmDelete(budget.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final dynamic status;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.status,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final spent = status?.spent ?? 0.0;
    final remaining = status?.remaining ?? budget.monthlyLimit;
    final percentage = status?.percentage ?? 0.0;
    final isWarning = status?.isWarning ?? false;
    final isExceeded = status?.isExceeded ?? false;

    final progressColor = isExceeded
        ? Colors.red
        : isWarning
            ? Colors.orange
            : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  budget.category,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Text(
                      '${CurrencyFormatter.format(spent)} / ${CurrencyFormatter.format(budget.monthlyLimit)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                color: progressColor,
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${percentage.toStringAsFixed(0)}% used',
                  style: TextStyle(
                    color: progressColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${CurrencyFormatter.format(remaining)} remaining',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (isWarning)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber,
                        size: 16,
                        color: isExceeded ? Colors.red : Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      isExceeded ? "Budget exceeded!" : "Budget warning!",
                      style: TextStyle(
                        color: isExceeded ? Colors.red : Colors.orange,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
