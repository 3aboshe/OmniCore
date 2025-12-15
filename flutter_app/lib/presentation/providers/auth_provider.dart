import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/datasources/local/database.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
  );
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await _repository.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.login(email, password);

      if (result['success'] == true) {
        final user = await _repository.getCurrentUser();
        state = AsyncValue.data(user);
        return result;
      } else {
        state = AsyncValue.data(null);
        return result;
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.register(data);

      if (result['success'] == true) {
        final user = await _repository.getCurrentUser();
        state = AsyncValue.data(user);
        return result;
      } else {
        state = AsyncValue.data(null);
        return result;
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }
}
