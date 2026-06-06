import '../../core/result/result.dart';
import '../models/admin_model.dart';

class AuthSession {
  const AuthSession({required this.token, required this.admin});

  final String token;
  final AdminModel admin;
}

abstract class AuthRepository {
  Future<Result<AuthSession?>> restoreSession();
  Future<Result<AuthSession>> login(String email, String password);
  Future<Result<void>> logout();
}
