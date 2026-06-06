import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/errors/app_exception.dart';
import '../core/security/session_store.dart';
import '../data/remote/production_api_client.dart';
import '../domain/models/admin_model.dart';

export '../core/errors/app_exception.dart'
    show ApiException, AuthException, NetworkException, ValidationException;

class ApiClient {
  ApiClient({ProductionApiClient? api, SessionStore? sessionStore})
    : this._(sessionStore ?? SessionStore(), api);

  ApiClient._(SessionStore sessionStore, ProductionApiClient? api)
    : _sessionStore = sessionStore,
      _localStorage = const FlutterSecureStorage(),
      _api = api ?? ProductionApiClient(sessionStore: sessionStore);

  final ProductionApiClient _api;
  final SessionStore _sessionStore;
  final FlutterSecureStorage _localStorage;
  static const _localCollectionsKey = 'mihaad.local_collections.v1';
  final Map<String, List<Map<String, dynamic>>> _localCollections = {
    '/children': <Map<String, dynamic>>[],
    '/sections': <Map<String, dynamic>>[],
    '/employees': <Map<String, dynamic>>[],
    '/transactions': <Map<String, dynamic>>[],
    '/subscriptions': <Map<String, dynamic>>[],
    '/attendance/children': <Map<String, dynamic>>[],
    '/attendance/employees': <Map<String, dynamic>>[],
  };
  String? _token;
  Map<String, dynamic>? admin;

  bool get isLoggedIn => _token?.isNotEmpty == true;
  bool get isLocalEmptyAccount => admin?['id'] == 'local-empty-admin';

  Future<void> restoreSession() async {
    final snapshot = await _sessionStore.read();
    if (snapshot == null || snapshot.isExpired) {
      await _sessionStore.clear();
      _token = null;
      admin = null;
      return;
    }
    _token = snapshot.accessToken;
    admin = snapshot.admin?.toLegacyMap();
    if (isLocalEmptyAccount) {
      await _loadLocalCollections();
    }
  }

  Future<void> loginDemo() async {
    final demoAdmin = const AdminModel(
      id: 'demo-admin',
      name: 'مدير مِهاد التجريبي',
      email: 'demo@mihaad.local',
      role: 'owner',
      permissions: [
        'children.read',
        'children.write',
        'attendance.manage',
        'finance.manage',
        'employees.manage',
        'subscriptions.manage',
      ],
    );
    await _saveDemoSession(demoAdmin);
  }

  Future<void> loginSupervisorDemo() async {
    const demoAdmin = AdminModel(
      id: 'demo-supervisor',
      name: 'Mihaad Supervisor',
      email: 'supervisor@mihaad.local',
      role: 'supervisor',
      permissions: [
        'children.read',
        'children.write',
        'attendance.manage',
        'employees.manage',
        'subscriptions.manage',
      ],
    );
    await _saveDemoSession(demoAdmin);
  }

  Future<void> loginEmptyAdmin() async {
    const emptyAdmin = AdminModel(
      id: 'local-empty-admin',
      name: 'Mihaad Admin',
      email: 'admin@mihaad.local',
      role: 'owner',
      permissions: [
        'children.read',
        'children.write',
        'attendance.manage',
        'finance.manage',
        'employees.manage',
        'subscriptions.manage',
      ],
    );
    await _saveDemoSession(emptyAdmin);
    await _loadLocalCollections();
  }

  Future<void> _saveDemoSession(AdminModel demoAdmin) async {
    _token = _demoToken();
    admin = demoAdmin.toLegacyMap();
    await _sessionStore.save(
      SessionSnapshot(
        accessToken: _token!,
        admin: demoAdmin,
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      ),
    );
  }

  Future<void> login(String email, String password) async {
    if (email.trim().toLowerCase() == 'demo@mihaad.local' &&
        password == '123456') {
      await loginDemo();
      return;
    }
    if (email.trim().toLowerCase() == 'supervisor@mihaad.local' &&
        password == 'Mihaad@2026') {
      await loginSupervisorDemo();
      return;
    }
    if (email.trim().toLowerCase() == 'admin@mihaad.local' &&
        password == 'Mihaad@2026#Admin') {
      await loginEmptyAdmin();
      return;
    }

    final json = await post('/auth/login', {
      'email': email,
      'password': password,
    }, auth: false);
    final payload = _payload(json);
    final accessToken = payload['accessToken']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthException('لم يصل رمز الدخول من الخادم');
    }

    final adminMap = _asMap(payload['admin']) ?? {};
    final adminModel = AdminModel.fromJson({
      'id': adminMap['id']?.toString() ?? 'admin',
      'name':
          adminMap['name']?.toString() ??
          adminMap['fullName']?.toString() ??
          adminMap['username']?.toString() ??
          'مدير النظام',
      'email': adminMap['email']?.toString() ?? email,
      'role': adminMap['role']?.toString() ?? 'manager',
      'permissions': adminMap['permissions'] ?? <String>[],
    });

    _token = accessToken;
    admin = adminModel.toLegacyMap();
    await _sessionStore.save(
      SessionSnapshot(
        accessToken: accessToken,
        admin: adminModel,
        expiresAt: _tryReadJwtExpiry(accessToken),
      ),
    );
  }

  Future<void> logout() async {
    try {
      await post('/auth/logout', {});
    } catch (_) {
      // Local logout must still complete when the remote session is gone.
    }
    _token = null;
    admin = null;
    await _sessionStore.clear();
  }

  Future<Map<String, dynamic>> profile() async {
    if (isLocalEmptyAccount) return Map<String, dynamic>.from(admin ?? {});
    final json = await get('/auth/me');
    final profile = _payload(json);
    await _applyAdminProfile(profile);
    return Map<String, dynamic>.from(admin ?? {});
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? photoPath,
  }) async {
    if (isLocalEmptyAccount) {
      await _applyAdminProfile({
        ...?admin,
        'name': name,
        'email': email,
        'phone': phone,
        if (photoPath != null) 'photoUrl': photoPath,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return Map<String, dynamic>.from(admin ?? {});
    }

    final json = await _api.sendMultipart(
      'PUT',
      '/auth/me',
      fields: {'name': name, 'email': email, 'phone': phone ?? ''},
      filePath: photoPath,
    );
    await _applyAdminProfile(_payload(json));
    return Map<String, dynamic>.from(admin ?? {});
  }

  Future<Map<String, dynamic>> deleteProfilePhoto() async {
    if (isLocalEmptyAccount) {
      final updated = Map<String, dynamic>.from(admin ?? {})
        ..remove('photoUrl')
        ..['updatedAt'] = DateTime.now().toIso8601String();
      await _applyAdminProfile(updated);
      return Map<String, dynamic>.from(admin ?? {});
    }

    final json = await _api.sendJson('DELETE', '/auth/me/photo');
    await _applyAdminProfile(_payload(json));
    return Map<String, dynamic>.from(admin ?? {});
  }

  Future<void> _applyAdminProfile(Map<String, dynamic> profile) async {
    final previous = admin ?? const <String, dynamic>{};
    final model = AdminModel.fromJson({
      'id': profile['id']?.toString() ?? previous['id']?.toString() ?? 'admin',
      'name':
          profile['name']?.toString() ??
          previous['name']?.toString() ??
          'مدير النظام',
      'email':
          profile['email']?.toString() ?? previous['email']?.toString() ?? '',
      'role':
          profile['role']?.toString() ??
          previous['role']?.toString() ??
          'manager',
      'permissions':
          profile['permissions'] ?? previous['permissions'] ?? <String>[],
      'phone': profile['phone']?.toString(),
      'photoUrl': profile['photoUrl']?.toString(),
      'createdAt': profile['createdAt']?.toString(),
      'updatedAt': profile['updatedAt']?.toString(),
    });
    admin = model.toLegacyMap();

    final snapshot = await _sessionStore.read();
    if (_token != null) {
      await _sessionStore.save(
        SessionSnapshot(
          accessToken: _token!,
          admin: model,
          expiresAt: snapshot?.expiresAt,
        ),
      );
    }
  }

  Future<Map<String, dynamic>> get(
    String path, [
    Map<String, dynamic>? params,
  ]) {
    if (isLocalEmptyAccount) return Future.value(_emptyResponse(path, params));
    return _api.sendJson('GET', path, params: params);
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    if (isLocalEmptyAccount && auth) {
      final result = _localCreate(path, body);
      await _saveLocalCollections();
      return result;
    }
    return _api.sendJson('POST', path, body: body, auth: auth);
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (isLocalEmptyAccount) {
      final result = _localUpdate(path, body);
      await _saveLocalCollections();
      return result;
    }
    return _api.sendJson('PUT', path, body: body);
  }

  Future<void> delete(String path) async {
    if (isLocalEmptyAccount) {
      _localDelete(path);
      await _saveLocalCollections();
      return;
    }
    await _api.sendJson('DELETE', path);
  }

  Future<Map<String, dynamic>> dashboardStats() => get('/dashboard/stats');
  Future<List<Map<String, dynamic>>> children([Map<String, dynamic>? params]) =>
      _list('/children', params);
  Future<List<Map<String, dynamic>>> sections([Map<String, dynamic>? params]) =>
      _list('/sections', params);
  Future<List<Map<String, dynamic>>> employees([
    Map<String, dynamic>? params,
  ]) => _list('/employees', params);
  Future<List<Map<String, dynamic>>> transactions([
    Map<String, dynamic>? params,
  ]) => _list('/transactions', params);
  Future<List<Map<String, dynamic>>> subscriptions([
    Map<String, dynamic>? params,
  ]) => _list('/subscriptions', params);
  Future<List<Map<String, dynamic>>> childAttendance([
    Map<String, dynamic>? params,
  ]) => _list('/attendance/children', params);
  Future<List<Map<String, dynamic>>> employeeAttendance([
    Map<String, dynamic>? params,
  ]) => _list('/attendance/employees', params);

  Future<List<Map<String, dynamic>>> _list(
    String path, [
    Map<String, dynamic>? params,
  ]) async {
    final json = await get(path, params);
    final data = json['data'];
    if (data is List) {
      final remoteItems = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      if (isLocalEmptyAccount) return remoteItems;
      return _mergeLocalItems(path, remoteItems);
    }
    return [];
  }

  Future<void> cacheLocal(String path, Map<String, dynamic> item) async {
    _localCreate(path, item);
    await _saveLocalCollections();
  }

  Map<String, dynamic> _payload(Map<String, dynamic> json) {
    final data = json['data'];
    return data is Map<String, dynamic> ? data : json;
  }

  Map<String, dynamic>? _asMap(Object? value) {
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  DateTime? _tryReadJwtExpiry(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalized)))
              as Map<String, dynamic>;
      final exp = int.tryParse('${payload['exp'] ?? ''}');
      if (exp == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (_) {
      return null;
    }
  }

  String _demoToken() {
    final payload = base64Url.encode(
      utf8.encode(
        jsonEncode({
          'sub': 'demo-admin',
          'exp':
              DateTime.now()
                  .add(const Duration(days: 7))
                  .millisecondsSinceEpoch ~/
              1000,
        }),
      ),
    );
    return 'demo.$payload.signature';
  }

  Map<String, dynamic> _emptyResponse(
    String path, [
    Map<String, dynamic>? params,
  ]) {
    if (path == '/subscriptions/expiring') {
      final days = int.tryParse('${params?['days'] ?? 7}') ?? 7;
      return {'success': true, 'data': _expiringSubscriptions(days)};
    }

    if (path == '/dashboard/stats') {
      final children = _localCollections['/children'] ?? const [];
      final employees = _localCollections['/employees'] ?? const [];
      final subscriptions = _localCollections['/subscriptions'] ?? const [];
      final transactions = _localCollections['/transactions'] ?? const [];
      final childAttendance =
          _localCollections['/attendance/children'] ?? const [];
      final income = _sumTransactions(transactions, 'INCOME');
      final expense = _sumTransactions(transactions, 'EXPENSE');
      final today = _todayIsoDate();
      final todayRecords = childAttendance
          .where((item) => '${item['date'] ?? ''}'.split('T').first == today)
          .toList();
      final todayPresent = todayRecords
          .where(
            (item) => item['status'] == 'PRESENT' || item['status'] == 'LATE',
          )
          .length;
      final todayAbsent = todayRecords
          .where((item) => item['status'] == 'ABSENT')
          .length;
      final attendanceTotal = todayPresent + todayAbsent;
      final expiringSoon = _expiringSubscriptions(7).length;
      final expired = subscriptions.where(_isExpiredSubscription).length;

      return {
        'success': true,
        'data': {
          'children': {
            'total': children.length,
            'active': children
                .where((item) => item['isActive'] != false)
                .length,
            'inactive': children
                .where((item) => item['isActive'] == false)
                .length,
          },
          'attendance': {
            'todayPresent': todayPresent,
            'todayAbsent': todayAbsent,
            'attendanceRate': attendanceTotal == 0
                ? 0
                : (todayPresent / attendanceTotal * 100).round(),
          },
          'finance': {
            'monthlyRevenue': income,
            'monthlyExpense': expense,
            'netBalance': income - expense,
          },
          'subscriptions': {
            'active': subscriptions
                .where(
                  (item) =>
                      !_isExpiredSubscription(item) &&
                      item['status'] != 'CANCELLED',
                )
                .length,
            'expiringSoon': expiringSoon,
            'expired': expired,
          },
          'employees': {
            'total': employees.length,
            'active': employees
                .where((item) => item['status'] != 'INACTIVE')
                .length,
          },
        },
      };
    }

    final collectionPath = _collectionPath(path);
    final collection = _localCollections[collectionPath];
    if (collection != null) {
      final data = collectionPath == '/sections'
          ? _sectionsWithCounts()
          : collection.map((item) => Map<String, dynamic>.from(item)).toList();
      return {'success': true, 'data': data};
    }

    return {'success': true, 'data': <Map<String, dynamic>>[]};
  }

  Map<String, dynamic> _localCreate(String path, Map<String, dynamic> body) {
    final collectionPath = _collectionPath(path);
    final collection = _localCollections[collectionPath];
    if (collection == null) return {'success': true, 'data': body};

    final existingAttendance = _existingAttendance(collectionPath, body);
    if (existingAttendance != null &&
        (path.endsWith('/checkin') || path.endsWith('/absent'))) {
      return {
        'success': true,
        'data': Map<String, dynamic>.from(existingAttendance),
      };
    }

    final idPrefix = collectionPath.replaceFirst('/', '').replaceAll('/', '-');
    final normalizedBody = _normalizeLocalCreateBody(path, body);
    final item = _decorateLocalItem(collectionPath, <String, dynamic>{
      'id':
          body['id'] ??
          'local-$idPrefix-${DateTime.now().millisecondsSinceEpoch}',
      ...normalizedBody,
    });
    collection.insert(0, item);
    return {'success': true, 'data': Map<String, dynamic>.from(item)};
  }

  Map<String, dynamic> _localUpdate(String path, Map<String, dynamic> body) {
    final collectionPath = _collectionPath(path);
    final id = path.endsWith('/checkout')
        ? _idBeforeLastPathPart(path)
        : _idFromPath(path);
    final collection = _localCollections[collectionPath];
    if (collection == null || id == null) {
      return {'success': true, 'data': body};
    }

    final index = collection.indexWhere((item) => item['id']?.toString() == id);
    final existing = index >= 0
        ? collection[index]
        : <String, dynamic>{'id': id};
    final normalizedBody = path.endsWith('/checkout')
        ? {'checkOut': DateTime.now().toIso8601String(), ...body}
        : body;
    final item = _decorateLocalItem(collectionPath, {
      ...existing,
      ...normalizedBody,
      'id': id,
    });
    if (index >= 0) {
      collection[index] = item;
    } else {
      collection.insert(0, item);
    }
    return {'success': true, 'data': Map<String, dynamic>.from(item)};
  }

  void _localDelete(String path) {
    final collection = _localCollections[_collectionPath(path)];
    final id = _idFromPath(path);
    if (collection == null || id == null) return;
    collection.removeWhere((item) => item['id']?.toString() == id);
  }

  Map<String, dynamic> _decorateLocalItem(
    String collectionPath,
    Map<String, dynamic> item,
  ) {
    if (collectionPath == '/children') {
      final sectionId = item['sectionId']?.toString();
      final sectionName =
          _localSectionName(sectionId) ?? sectionId ?? 'بدون فصل';
      item['guardianPhone'] = item['guardianPhone'] ?? item['phone'];
      item['status'] = item['isActive'] == false ? 'INACTIVE' : 'ACTIVE';
      item['section'] = item['section'] ?? {'name': sectionName};
    } else if (collectionPath == '/sections') {
      item['_count'] = item['_count'] ?? {'children': 0, 'teachers': 0};
    } else if (collectionPath == '/employees') {
      item['status'] = item['status'] ?? 'ACTIVE';
    } else if (collectionPath == '/transactions') {
      item['date'] =
          item['date'] ?? DateTime.now().toIso8601String().split('T').first;
      item['type'] = item['type'] ?? 'INCOME';
      item['paymentMethod'] = item['paymentMethod'] ?? 'CASH';
    } else if (collectionPath == '/subscriptions') {
      item['totalAmount'] =
          (num.tryParse('${item['price'] ?? 0}') ?? 0) +
          (num.tryParse('${item['extraFees'] ?? 0}') ?? 0);
      item['status'] = item['status'] ?? 'ACTIVE';
      item['child'] = item['child'] ?? {'name': item['childId'] ?? 'غير محدد'};
    } else if (collectionPath == '/attendance/children') {
      final childId = item['childId']?.toString();
      final child = _localEntity('/children', childId);
      item['date'] = item['date'] ?? _todayIsoDate();
      item['status'] =
          item['status'] ??
          ((num.tryParse('${item['lateMinutes'] ?? 0}') ?? 0) > 0
              ? 'LATE'
              : 'PRESENT');
      if (item['status'] == 'ABSENT') {
        item['checkIn'] = null;
        item['checkOut'] = null;
        item['lateMinutes'] = 0;
      } else {
        item['checkIn'] =
            item['checkIn'] ??
            _dateTimeTodayAt(item['checkInTime']?.toString());
        if (item['status'] == 'PRESENT') {
          item['lateMinutes'] = 0;
        } else if (item['status'] == 'LATE') {
          final lateMinutes = num.tryParse('${item['lateMinutes'] ?? 0}') ?? 0;
          item['lateMinutes'] = lateMinutes > 0 ? lateMinutes : 10;
        }
      }
      item['sectionId'] = item['sectionId'] ?? child?['sectionId'];
      item['child'] =
          item['child'] ??
          {
            'id': childId,
            'name': child?['name'] ?? childId ?? 'طفل',
            'phone': child?['phone'],
            'sectionId': item['sectionId'],
          };
    } else if (collectionPath == '/attendance/employees') {
      final employeeId = item['employeeId']?.toString();
      final employee = _localEntity('/employees', employeeId);
      item['date'] = item['date'] ?? _todayIsoDate();
      item['status'] =
          item['status'] ??
          ((num.tryParse('${item['lateMinutes'] ?? 0}') ?? 0) > 0
              ? 'LATE'
              : 'PRESENT');
      if (item['status'] == 'ABSENT') {
        item['checkIn'] = null;
        item['checkOut'] = null;
        item['lateMinutes'] = 0;
      } else {
        item['checkIn'] =
            item['checkIn'] ??
            _dateTimeTodayAt(item['checkInTime']?.toString());
        if (item['status'] == 'PRESENT') {
          item['lateMinutes'] = 0;
        } else if (item['status'] == 'LATE') {
          final lateMinutes = num.tryParse('${item['lateMinutes'] ?? 0}') ?? 0;
          item['lateMinutes'] = lateMinutes > 0 ? lateMinutes : 10;
        }
      }
      item['employee'] =
          item['employee'] ??
          {
            'id': employeeId,
            'name': employee?['name'] ?? employeeId ?? 'موظف',
            'jobTitle': employee?['jobTitle'],
            'status': employee?['status'],
          };
    }
    return item;
  }

  String _collectionPath(String path) {
    final cleanPath = path.split('?').first;
    for (final key in _localCollections.keys) {
      if (cleanPath == key || cleanPath.startsWith('$key/')) return key;
    }
    return cleanPath;
  }

  String? _idFromPath(String path) {
    final parts = path
        .split('?')
        .first
        .split('/')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length < 2) return null;
    return parts.last;
  }

  String? _idBeforeLastPathPart(String path) {
    final parts = path
        .split('?')
        .first
        .split('/')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length < 3) return null;
    return parts[parts.length - 2];
  }

  String? _localSectionName(String? sectionId) {
    if (sectionId == null || sectionId.isEmpty) return null;
    final sections = _localCollections['/sections'] ?? const [];
    for (final section in sections) {
      if (section['id']?.toString() == sectionId) {
        return section['name']?.toString();
      }
    }
    return null;
  }

  Map<String, dynamic>? _localEntity(String collectionPath, String? id) {
    if (id == null || id.isEmpty) return null;
    final collection = _localCollections[collectionPath] ?? const [];
    for (final item in collection) {
      if (item['id']?.toString() == id) return item;
    }
    return null;
  }

  List<Map<String, dynamic>> _sectionsWithCounts() {
    final sections = _localCollections['/sections'] ?? const [];
    final children = _localCollections['/children'] ?? const [];
    return sections.map((section) {
      final id = section['id']?.toString();
      final count = children
          .where((child) => child['sectionId']?.toString() == id)
          .length;
      return {
        ...section,
        '_count': {
          ...Map<String, dynamic>.from(section['_count'] as Map? ?? {}),
          'children': count,
        },
        'childrenCount': count,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _mergeLocalItems(
    String path,
    List<Map<String, dynamic>> remoteItems,
  ) {
    final localItems = _localCollections[_collectionPath(path)] ?? const [];
    if (localItems.isEmpty) return remoteItems;
    final seen = <String>{};
    final output = <Map<String, dynamic>>[];
    for (final item in [...localItems, ...remoteItems]) {
      final id = item['id']?.toString();
      if (id != null && id.isNotEmpty && !seen.add(id)) continue;
      output.add(Map<String, dynamic>.from(item));
    }
    return output;
  }

  Map<String, dynamic>? _existingAttendance(
    String collectionPath,
    Map<String, dynamic> body,
  ) {
    if (collectionPath != '/attendance/children' &&
        collectionPath != '/attendance/employees') {
      return null;
    }
    final entityKey = collectionPath == '/attendance/children'
        ? 'childId'
        : 'employeeId';
    final entityId = body[entityKey]?.toString();
    final date = (body['date'] ?? _todayIsoDate()).toString().split('T').first;
    if (entityId == null || entityId.isEmpty) return null;
    final collection = _localCollections[collectionPath] ?? const [];
    for (final item in collection) {
      final itemDate = (item['date'] ?? '').toString().split('T').first;
      if (item[entityKey]?.toString() == entityId && itemDate == date) {
        return item;
      }
    }
    return null;
  }

  Map<String, dynamic> _normalizeLocalCreateBody(
    String path,
    Map<String, dynamic> body,
  ) {
    if (path.endsWith('/absent')) {
      return {
        ...body,
        'status': 'ABSENT',
        'date': body['date'] ?? _todayIsoDate(),
      };
    }
    if (path.endsWith('/checkin')) {
      return {...body, 'date': _todayIsoDate()};
    }
    return body;
  }

  String _todayIsoDate() => DateTime.now().toIso8601String().split('T').first;

  String _dateTimeTodayAt(String? hhmm) {
    final now = DateTime.now();
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hhmm ?? '');
    if (match == null) return now.toIso8601String();
    final hour = int.tryParse(match.group(1) ?? '') ?? now.hour;
    final minute = int.tryParse(match.group(2) ?? '') ?? now.minute;
    return DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    ).toIso8601String();
  }

  List<Map<String, dynamic>> _expiringSubscriptions(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final limit = today.add(Duration(days: days));
    final subscriptions = _localCollections['/subscriptions'] ?? const [];
    return subscriptions
        .where((item) {
          if (item['status'] != null && item['status'] != 'ACTIVE') {
            return false;
          }
          final endDate = DateTime.tryParse('${item['endDate'] ?? ''}');
          if (endDate == null) return false;
          final normalized = DateTime(endDate.year, endDate.month, endDate.day);
          return !normalized.isBefore(today) && !normalized.isAfter(limit);
        })
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  bool _isExpiredSubscription(Map<String, dynamic> item) {
    if (item['status'] == 'EXPIRED') return true;
    final endDate = DateTime.tryParse('${item['endDate'] ?? ''}');
    if (endDate == null) return false;
    final today = DateTime.now();
    return DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    ).isBefore(DateTime(today.year, today.month, today.day));
  }

  Future<void> _loadLocalCollections() async {
    final raw = await _localStorage.read(key: _localCollectionsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      for (final entry in _localCollections.entries) {
        final value = decoded[entry.key];
        entry.value
          ..clear()
          ..addAll(
            value is List
                ? value.whereType<Map>().map(
                    (item) => Map<String, dynamic>.from(item),
                  )
                : const <Map<String, dynamic>>[],
          );
      }
    } catch (_) {
      // Ignore corrupted local cache; the app can continue with empty data.
    }
  }

  Future<void> _saveLocalCollections() async {
    await _localStorage.write(
      key: _localCollectionsKey,
      value: jsonEncode(_localCollections),
    );
  }

  num _sumTransactions(List<Map<String, dynamic>> items, String type) {
    return items
        .where((item) => item['type'] == type)
        .fold<num>(
          0,
          (sum, item) => sum + (num.tryParse('${item['amount'] ?? 0}') ?? 0),
        );
  }
}
