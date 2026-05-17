import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/repositories/category_repository.dart';
import '../../../core/providers/repository_providers.dart';

class CategoriesNotifier extends StateNotifier<List<String>> {
  final CategoryRepository _repository;

  CategoriesNotifier(this._repository) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final cats = await _repository.getAll();
    state = cats;
  }

  Future<void> addCategory(String category) async {
    if (category.trim().isEmpty || state.contains(category.trim())) return;
    state = [...state, category.trim()];
    await _repository.saveAll(state);
  }

  Future<void> deleteCategory(String category) async {
    state = state.where((c) => c != category).toList();
    await _repository.saveAll(state);
  }

  List<String> get categories => state;
}

final categoriesProvider =
    StateNotifierProvider<CategoriesNotifier, List<String>>((ref) {
  return CategoriesNotifier(ref.watch(categoryRepositoryProvider));
});
