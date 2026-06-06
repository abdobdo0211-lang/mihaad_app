import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/admin_model.dart';

class SessionSnapshot {
  const SessionSnapshot({
    required this.accessToken,
    required this.admin,
    this.expiresAt,
  });

  final String accessToken;
  final AdminModel? admin;
  final DateTime? expiresAt;

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
}

class SessionStore {
  SessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'mihaad.access_token';
  static const _adminKey = 'mihaad.admin';
  static const _expiresAtKey = 'mihaad.expires_at';

  final FlutterSecureStorage _storage;

  Future<SessionSnapshot?> read() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;

    final adminJson = await _storage.read(key: _adminKey);
    final expiresText = await _storage.read(key: _expiresAtKey);
    final admin = adminJson == null
        ? null
        : AdminModel.fromJson(jsonDecode(adminJson) as Map<String, dynamic>);

    return SessionSnapshot(
      accessToken: token,
      admin: admin,
      expiresAt: expiresText == null ? null : DateTime.tryParse(expiresText),
    );
  }

  Future<void> save(SessionSnapshot session) async {
    await _storage.write(key: _tokenKey, value: session.accessToken);
    if (session.admin != null) {
      await _storage.write(
        key: _adminKey,
        value: jsonEncode(session.admin!.toJson()),
      );
    }
    if (session.expiresAt != null) {
      await _storage.write(
        key: _expiresAtKey,
        value: session.expiresAt!.toIso8601String(),
      );
    }
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _adminKey),
      _storage.delete(key: _expiresAtKey),
    ]);
  }
}
