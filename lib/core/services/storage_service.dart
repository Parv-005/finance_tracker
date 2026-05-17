import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/transaction.dart';
import '../utils/app_logger.dart';

class StorageService {
  static const String transactionsKey = "transactions";
  static const String categoriesKey = "categories";
  static const String userKey = "username";

  final _logger = AppLogger('StorageService');

  Future<void> saveTransactions(List<TransactionModel> txs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = txs.map((t) => t.toJson()).toList();
      await prefs.setString(transactionsKey, jsonEncode(data));
      _logger.info('Saved ${txs.length} transactions');
    } catch (e) {
      _logger.error('Failed to save transactions', e);
    }
  }

  Future<List<TransactionModel>> loadTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(transactionsKey);
      if (data != null) {
        final decoded = jsonDecode(data) as List;
        final txs = decoded.map((e) => TransactionModel.fromJson(e)).toList();
        _logger.info('Loaded ${txs.length} transactions');
        return txs;
      }
      return [];
    } catch (e) {
      _logger.error('Failed to load transactions', e);
      return [];
    }
  }

  Future<void> saveCategories(List<String> cats) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(categoriesKey, cats);
      _logger.info('Saved ${cats.length} categories');
    } catch (e) {
      _logger.error('Failed to save categories', e);
    }
  }

  Future<List<String>> loadCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cats = prefs.getStringList(categoriesKey) ?? ["Food", "Transport", "Other"];
      _logger.info('Loaded ${cats.length} categories');
      return cats;
    } catch (e) {
      _logger.error('Failed to load categories', e);
      return ["Food", "Transport", "Other"];
    }
  }

  Future<void> saveUser(String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(userKey, username);
      _logger.info('Saved user: $username');
    } catch (e) {
      _logger.error('Failed to save user', e);
    }
  }

  Future<String?> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = prefs.getString(userKey);
      _logger.info('Loaded user: $user');
      return user;
    } catch (e) {
      _logger.error('Failed to load user', e);
      return null;
    }
  }
}
