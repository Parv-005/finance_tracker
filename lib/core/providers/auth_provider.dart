import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import 'storage_provider.dart';

class AuthNotifier extends StateNotifier<String?> {
  final StorageService _storage;

  AuthNotifier(this._storage) : super(null);

  Future<void> loadUser() async {
    final user = await _storage.loadUser();
    state = user;
  }

  Future<void> login(String username) async {
    await _storage.saveUser(username);
    state = username;
  }

  Future<void> logout() async {
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, String?>((ref) {
  return AuthNotifier(ref.watch(storageServiceProvider));
});
