import '../services/storage_service.dart';

class CategoryRepository {
  final StorageService _storage;

  CategoryRepository(this._storage);

  Future<List<String>> getAll() async {
    try {
      return await _storage.loadCategories();
    } catch (e) {
      return ['Food', 'Transport', 'Other'];
    }
  }

  Future<void> saveAll(List<String> categories) async {
    await _storage.saveCategories(categories);
  }

  Future<void> add(String category) async {
    final categories = await getAll();
    if (!categories.contains(category)) {
      categories.add(category);
      await saveAll(categories);
    }
  }

  Future<void> delete(String category) async {
    final categories = await getAll();
    categories.remove(category);
    await saveAll(categories);
  }
}
