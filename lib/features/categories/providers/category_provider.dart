import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/providers/storage_provider.dart';

class CategoriesNotifier extends StateNotifier<List<String>> {
  final StorageService _storage;

  CategoriesNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final cats = await _storage.loadCategories();
    state = cats;
  }

  Future<void> addCategory(String category) async {
    if (category.trim().isEmpty || state.contains(category.trim())) return;
    state = [...state, category.trim()];
    await _storage.saveCategories(state);
  }

  Future<void> deleteCategory(String category) async {
    state = state.where((c) => c != category).toList();
    await _storage.saveCategories(state);
  }

  List<String> get categories => state;
}

final categoriesProvider =
    StateNotifierProvider<CategoriesNotifier, List<String>>((ref) {
  return CategoriesNotifier(ref.watch(storageServiceProvider));
});
