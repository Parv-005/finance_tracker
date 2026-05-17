import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/transaction.dart';

class StorageService {
  static const String transactionsKey = "transactions";
  static const String categoriesKey = "categories";
  static const String userKey = "username";

  Future<void> saveTransactions(List<TransactionModel> txs) async {
    final prefs = await SharedPreferences.getInstance();
    final data = txs.map((t) => t.toJson()).toList();
    await prefs.setString(transactionsKey, jsonEncode(data));
  }

  Future<List<TransactionModel>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(transactionsKey);
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      return decoded.map((e) => TransactionModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> saveCategories(List<String> cats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(categoriesKey, cats);
  }

  Future<List<String>> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(categoriesKey) ?? ["Food", "Transport", "Other"];
  }

  Future<void> saveUser(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, username);
  }

  Future<String?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userKey);
  }
}
