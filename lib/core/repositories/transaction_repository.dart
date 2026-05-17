import '../services/storage_service.dart';
import '../../models/transaction.dart';

class TransactionRepository {
  final StorageService _storage;

  TransactionRepository(this._storage);

  Future<List<TransactionModel>> getAll() async {
    try {
      return await _storage.loadTransactions();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveAll(List<TransactionModel> transactions) async {
    await _storage.saveTransactions(transactions);
  }

  Future<void> add(TransactionModel transaction) async {
    final transactions = await getAll();
    transactions.add(transaction);
    await saveAll(transactions);
  }

  Future<void> delete(String id) async {
    final transactions = await getAll();
    transactions.removeWhere((tx) => tx.id == id);
    await saveAll(transactions);
  }

  Future<void> update(TransactionModel updated) async {
    final transactions = await getAll();
    final index = transactions.indexWhere((tx) => tx.id == updated.id);
    if (index != -1) {
      transactions[index] = updated;
      await saveAll(transactions);
    }
  }
}
