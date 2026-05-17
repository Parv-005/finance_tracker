import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../models/transaction.dart';

class TransactionsNotifier extends StateNotifier<List<TransactionModel>> {
  final StorageService _storage;

  TransactionsNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final txs = await _storage.loadTransactions();
    state = txs;
  }

  Future<void> addTransaction(TransactionModel tx) async {
    state = [...state, tx];
    await _storage.saveTransactions(state);
  }

  Future<void> deleteTransaction(String id) async {
    state = state.where((tx) => tx.id != id).toList();
    await _storage.saveTransactions(state);
  }

  Future<void> updateTransaction(TransactionModel updatedTx) async {
    state = state.map((tx) => tx.id == updatedTx.id ? updatedTx : tx).toList();
    await _storage.saveTransactions(state);
  }

  double get totalIncome {
    return state
        .where((tx) => tx.isIncome)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get totalExpense {
    return state
        .where((tx) => !tx.isIncome)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get balance => totalIncome - totalExpense;

  Map<String, double> getCategoryTotals({List<TransactionModel>? transactions}) {
    final txs = transactions ?? state;
    final Map<String, double> totals = {};
    for (final tx in txs.where((t) => !t.isIncome)) {
      totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
    }
    return totals;
  }

  Map<String, double> getCategoryIncome({List<TransactionModel>? transactions}) {
    final txs = transactions ?? state;
    final Map<String, double> totals = {};
    for (final tx in txs.where((t) => t.isIncome)) {
      totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
    }
    return totals;
  }
}

final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, List<TransactionModel>>((ref) {
  return TransactionsNotifier(ref.watch(storageServiceProvider));
});
