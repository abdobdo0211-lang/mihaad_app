import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/auth_repository.dart';
import 'app_providers.dart';

class AuthController extends StateNotifier<AsyncValue<AuthSession?>> {
  AuthController(this._repository) : super(const AsyncLoading()) {
    restore();
  }

  final AuthRepository _repository;

  Future<void> restore() async {
    state = const AsyncLoading();
    final result = await _repository.restoreSession();
    state = result.when(
      success: AsyncData.new,
      failure: (error) => AsyncError(error, StackTrace.current),
    );
  }

  Future<bool> login(String email, String password) async {
    state = const AsyncLoading();
    final result = await _repository.login(email, password);
    return result.when(
      success: (session) {
        state = AsyncData(session);
        return true;
      },
      failure: (error) {
        state = AsyncError(error, StackTrace.current);
        return false;
      },
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthSession?>>((ref) {
      return AuthController(ref.watch(authRepositoryProvider));
    });
