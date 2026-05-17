import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/repositories/budget_repository.dart';
import '../../../models/budget.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../../core/utils/analytics_calculator.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

class BudgetNotifier extends StateNotifier<List<Budget>> {
  final BudgetRepository _repository;

  BudgetNotifier(this._repository) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repository.getAll();
  }

  Future<void> addBudget(Budget budget) async {
    state = [...state, budget];
    await _repository.saveAll(state);
  }

  Future<void> deleteBudget(String id) async {
    state = state.where((b) => b.id != id).toList();
    await _repository.saveAll(state);
  }

  Future<void> updateBudget(Budget updated) async {
    state = state.map((b) => b.id == updated.id ? updated : b).toList();
    await _repository.saveAll(state);
  }
}

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, List<Budget>>((ref) {
  return BudgetNotifier(ref.watch(budgetRepositoryProvider));
});

final budgetStatusProvider = Provider<Map<String, BudgetStatus>>((ref) {
  final budgets = ref.watch(budgetProvider);
  final transactions = ref.watch(transactionsProvider);
  final now = DateTime.now();

  final monthlyExpenses = transactions.where((tx) {
    final d = DateTime.parse(tx.date);
    return !tx.isIncome && d.month == now.month && d.year == now.year;
  }).toList();

  final currentSpending = AnalyticsCalculator.categoryBreakdown(monthlyExpenses);

  final Map<String, BudgetStatus> statuses = {};
  for (final budget in budgets) {
    final spent = currentSpending[budget.category] ?? 0.0;
    final percentage = budget.monthlyLimit > 0
        ? (spent / budget.monthlyLimit * 100).clamp(0.0, 100.0).toDouble()
        : 0.0;
    statuses[budget.id] = BudgetStatus(
      budget: budget,
      spent: spent,
      remaining: budget.monthlyLimit - spent,
      percentage: percentage,
    );
  }
  return statuses;
});

class BudgetStatus {
  final Budget budget;
  final double spent;
  final double remaining;
  final double percentage;

  const BudgetStatus({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentage,
  });

  bool get isWarning => percentage >= 80;
  bool get isExceeded => percentage >= 100;
}
