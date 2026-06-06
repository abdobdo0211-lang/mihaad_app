import '../../core/result/result.dart';
import '../../core/security/session_store.dart';
import '../../domain/models/admin_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../remote/production_api_client.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ProductionApiClient api,
    required SessionStore sessionStore,
  }) : _api = api,
       _sessionStore = sessionStore;

  final ProductionApiClient _api;
  final SessionStore _sessionStore;

  @override
  Future<Result<AuthSession?>> restoreSession() {
    return guardResult(() async {
      final snapshot = await _sessionStore.read();
      if (snapshot == null || snapshot.isExpired || snapshot.admin == null) {
        await _sessionStore.clear();
        return null;
      }
      return AuthSession(token: snapshot.accessToken, admin: snapshot.admin!);
    });
  }

  @override
  Future<Result<AuthSession>> login(String email, String password) {
    return guardResult(() async {
      final json = await _api.sendJson(
        'POST',
        '/auth/login',
        body: {'email': email, 'password': password},
        auth: false,
      );
      final data = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;
      final token = data['accessToken']?.toString() ?? '';
      final adminMap = data['admin'] is Map
          ? Map<String, dynamic>.from(data['admin'] as Map)
          : <String, dynamic>{};
      final admin = AdminModel.fromJson({
        'id': adminMap['id']?.toString() ?? 'admin',
        'name':
            adminMap['name']?.toString() ??
            adminMap['fullName']?.toString() ??
            'مدير النظام',
        'email': adminMap['email']?.toString() ?? email,
        'role': adminMap['role']?.toString() ?? 'manager',
        'permissions': adminMap['permissions'] ?? <String>[],
      });
      await _sessionStore.save(
        SessionSnapshot(
          accessToken: token,
          admin: admin,
          expiresAt: _tryReadJwtExpiry(token),
        ),
      );
      return AuthSession(token: token, admin: admin);
    });
  }

  @override
  Future<Result<void>> logout() {
    return guardResult(() async {
      try {
        await _api.sendJson('POST', '/auth/logout', body: {});
      } finally {
        await _sessionStore.clear();
      }
    });
  }

  DateTime? _tryReadJwtExpiry(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return null;
    return null;
  }
}
