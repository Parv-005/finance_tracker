import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/budget.dart';

class BudgetRepository {
  static const String _key = 'budgets';

  Future<List<Budget>> getAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_key);
      if (data == null) return [];
      final decoded = jsonDecode(data) as List;
      return decoded.map((e) => Budget.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveAll(List<Budget> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(budgets.map((b) => b.toJson()).toList());
    await prefs.setString(_key, data);
  }

  Future<void> add(Budget budget) async {
    final budgets = await getAll();
    budgets.add(budget);
    await saveAll(budgets);
  }

  Future<void> delete(String id) async {
    final budgets = await getAll();
    budgets.removeWhere((b) => b.id == id);
    await saveAll(budgets);
  }

  Future<void> update(Budget updated) async {
    final budgets = await getAll();
    final index = budgets.indexWhere((b) => b.id == updated.id);
    if (index != -1) {
      budgets[index] = updated;
      await saveAll(budgets);
    }
  }
}
