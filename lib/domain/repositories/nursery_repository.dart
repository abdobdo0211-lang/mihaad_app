import '../../core/result/result.dart';
import '../models/attendance_record_model.dart';
import '../models/child_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/employee_model.dart';
import '../models/section_model.dart';
import '../models/subscription_model.dart';
import '../models/transaction_model.dart';

abstract class NurseryRepository {
  Future<Result<DashboardStatsModel>> dashboardStats();
  Future<Result<List<ChildModel>>> children({String? query, int page = 1});
  Future<Result<List<SectionModel>>> sections({String? query, int page = 1});
  Future<Result<List<EmployeeModel>>> employees({String? query, int page = 1});
  Future<Result<List<TransactionModel>>> transactions({
    String? query,
    int page = 1,
  });
  Future<Result<List<SubscriptionModel>>> subscriptions({
    String? query,
    int page = 1,
  });
  Future<Result<List<AttendanceRecordModel>>> childAttendance();
  Future<Result<List<AttendanceRecordModel>>> employeeAttendance();
}
