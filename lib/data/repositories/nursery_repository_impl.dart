import '../../core/result/result.dart';
import '../../domain/models/attendance_record_model.dart';
import '../../domain/models/child_model.dart';
import '../../domain/models/dashboard_stats_model.dart';
import '../../domain/models/employee_model.dart';
import '../../domain/models/section_model.dart';
import '../../domain/models/subscription_model.dart';
import '../../domain/models/transaction_model.dart';
import '../../domain/repositories/nursery_repository.dart';
import '../local/offline_database.dart';
import '../remote/production_api_client.dart';

class NurseryRepositoryImpl implements NurseryRepository {
  NurseryRepositoryImpl({
    required ProductionApiClient api,
    required OfflineDatabase database,
  }) : _api = api,
       _database = database;

  final ProductionApiClient _api;
  final OfflineDatabase _database;

  @override
  Future<Result<DashboardStatsModel>> dashboardStats() {
    return guardResult(() async {
      final json = await _api.sendJson('GET', '/dashboard/stats');
      final data = Map<String, dynamic>.from(json['data'] as Map? ?? json);
      return DashboardStatsModel.fromLegacyJson(data);
    });
  }

  @override
  Future<Result<List<ChildModel>>> children({String? query, int page = 1}) {
    return _list(
      collection: 'children',
      path: '/children',
      query: query,
      page: page,
      mapper: _childFromJson,
    );
  }

  @override
  Future<Result<List<SectionModel>>> sections({String? query, int page = 1}) {
    return _list(
      collection: 'sections',
      path: '/sections',
      query: query,
      page: page,
      mapper: (json) => SectionModel.fromJson({
        'id': json['id']?.toString() ?? json['name']?.toString() ?? '',
        'name': json['name']?.toString() ?? '',
        'capacity': int.tryParse('${json['capacity'] ?? 0}') ?? 0,
        'childrenCount':
            int.tryParse(
              '${json['childrenCount'] ?? (json['_count'] is Map ? (json['_count'] as Map)['children'] : 0)}',
            ) ??
            0,
        'teacherName': (json['teacher'] is Map)
            ? (json['teacher'] as Map)['name']?.toString()
            : json['teacherName']?.toString(),
      }),
    );
  }

  @override
  Future<Result<List<EmployeeModel>>> employees({String? query, int page = 1}) {
    return _list(
      collection: 'employees',
      path: '/employees',
      query: query,
      page: page,
      mapper: (json) => EmployeeModel.fromJson({
        'id': json['id']?.toString() ?? json['name']?.toString() ?? '',
        'name': json['name']?.toString() ?? '',
        'jobTitle': json['jobTitle']?.toString() ?? json['role']?.toString(),
        'status': json['status']?.toString() ?? 'ACTIVE',
        'salary': num.tryParse('${json['baseSalary'] ?? json['salary'] ?? ''}'),
      }),
    );
  }

  @override
  Future<Result<List<TransactionModel>>> transactions({
    String? query,
    int page = 1,
  }) {
    return _list(
      collection: 'transactions',
      path: '/transactions',
      query: query,
      page: page,
      mapper: (json) => TransactionModel.fromJson({
        'id': json['id']?.toString() ?? json['title']?.toString() ?? '',
        'title':
            json['title']?.toString() ?? json['description']?.toString() ?? '',
        'amount': num.tryParse('${json['amount'] ?? 0}') ?? 0,
        'type': json['type']?.toString() ?? 'INCOME',
        'date': json['date'] ?? json['createdAt'],
      }),
    );
  }

  @override
  Future<Result<List<SubscriptionModel>>> subscriptions({
    String? query,
    int page = 1,
  }) {
    return _list(
      collection: 'subscriptions',
      path: '/subscriptions',
      query: query,
      page: page,
      mapper: (json) => SubscriptionModel.fromJson({
        'id': json['id']?.toString() ?? json['child']?.toString() ?? '',
        'childId': json['childId']?.toString() ?? '',
        'childName': (json['child'] is Map)
            ? (json['child'] as Map)['name']?.toString() ?? ''
            : json['childName']?.toString() ?? '',
        'totalAmount': num.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
        'type': json['type']?.toString() ?? 'MONTHLY',
        'status': json['status']?.toString() ?? 'ACTIVE',
        'endDate': json['endDate'],
      }),
    );
  }

  @override
  Future<Result<List<AttendanceRecordModel>>> childAttendance() {
    return _attendance('/attendance/children', 'child');
  }

  @override
  Future<Result<List<AttendanceRecordModel>>> employeeAttendance() {
    return _attendance('/attendance/employees', 'employee');
  }

  Future<Result<List<T>>> _list<T>({
    required String collection,
    required String path,
    required T Function(Map<String, dynamic> json) mapper,
    String? query,
    int page = 1,
  }) {
    return guardResult(() async {
      try {
        final json = await _api.sendJson(
          'GET',
          path,
          params: {'page': page, if (query?.isNotEmpty == true) 'q': query},
        );
        final data = (json['data'] as List? ?? const [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        for (final item in data) {
          await _database.cacheJson(
            collection: collection,
            remoteId: item['id']?.toString() ?? item.hashCode.toString(),
            payload: item,
          );
        }
        return data.map(mapper).toList();
      } catch (_) {
        final cached = await _database.readCollection(collection);
        if (cached.isEmpty) rethrow;
        return cached.map(mapper).toList();
      }
    });
  }

  Future<Result<List<AttendanceRecordModel>>> _attendance(
    String path,
    String kind,
  ) {
    return guardResult(() async {
      final json = await _api.sendJson('GET', path);
      final data = (json['data'] as List? ?? const []).whereType<Map>();
      return data.map((item) {
        final map = Map<String, dynamic>.from(item);
        final nested = map[kind] is Map ? map[kind] as Map : const {};
        return AttendanceRecordModel.fromJson({
          'id': map['id']?.toString() ?? map.hashCode.toString(),
          'personId':
              nested['id']?.toString() ?? map['personId']?.toString() ?? '',
          'personName':
              nested['name']?.toString() ?? map['name']?.toString() ?? '',
          'kind': kind,
          'status': map['status']?.toString() ?? 'READY',
          'checkInAt': map['checkInAt'],
          'checkOutAt': map['checkOutAt'],
          'pickupVerifiedBy': map['pickupVerifiedBy'],
          'late': map['late'] == true,
        });
      }).toList();
    });
  }

  ChildModel _childFromJson(Map<String, dynamic> json) {
    return ChildModel.fromJson({
      'id': json['id']?.toString() ?? json['name']?.toString() ?? '',
      'name': json['name']?.toString() ?? json['fullName']?.toString() ?? '',
      'guardianName': json['guardianName']?.toString(),
      'guardianPhone': json['guardianPhone']?.toString(),
      'sectionName': (json['section'] is Map)
          ? (json['section'] as Map)['name']?.toString()
          : json['sectionName']?.toString(),
      'status': json['status']?.toString() ?? 'ACTIVE',
      'photoUrl': json['photoUrl']?.toString(),
      'medicalNotes': json['medicalNotes']?.toString(),
      'emergencyContacts': json['emergencyContacts'] ?? <String>[],
    });
  }
}
