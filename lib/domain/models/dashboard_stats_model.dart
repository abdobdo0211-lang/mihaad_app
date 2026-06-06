import 'package:json_annotation/json_annotation.dart';

part 'dashboard_stats_model.g.dart';

@JsonSerializable()
class DashboardStatsModel {
  const DashboardStatsModel({
    required this.childrenTotal,
    required this.childrenActive,
    required this.todayPresent,
    required this.todayAbsent,
    required this.attendanceRate,
    required this.monthlyRevenue,
    required this.monthlyExpense,
    required this.expiringSubscriptions,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) =>
      _$DashboardStatsModelFromJson(json);

  factory DashboardStatsModel.fromLegacyJson(Map<String, dynamic> json) {
    final children = Map<String, dynamic>.from(json['children'] as Map? ?? {});
    final attendance = Map<String, dynamic>.from(
      json['attendance'] as Map? ?? {},
    );
    final finance = Map<String, dynamic>.from(json['finance'] as Map? ?? {});
    final subscriptions = Map<String, dynamic>.from(
      json['subscriptions'] as Map? ?? {},
    );
    return DashboardStatsModel(
      childrenTotal: int.tryParse('${children['total'] ?? 0}') ?? 0,
      childrenActive: int.tryParse('${children['active'] ?? 0}') ?? 0,
      todayPresent: int.tryParse('${attendance['todayPresent'] ?? 0}') ?? 0,
      todayAbsent: int.tryParse('${attendance['todayAbsent'] ?? 0}') ?? 0,
      attendanceRate:
          num.tryParse(
            '${attendance['attendanceRate'] ?? 0}'.replaceAll('%', ''),
          ) ??
          0,
      monthlyRevenue: num.tryParse('${finance['monthlyRevenue'] ?? 0}') ?? 0,
      monthlyExpense: num.tryParse('${finance['monthlyExpense'] ?? 0}') ?? 0,
      expiringSubscriptions:
          int.tryParse('${subscriptions['expiringSoon'] ?? 0}') ?? 0,
    );
  }

  final int childrenTotal;
  final int childrenActive;
  final int todayPresent;
  final int todayAbsent;
  final num attendanceRate;
  final num monthlyRevenue;
  final num monthlyExpense;
  final int expiringSubscriptions;

  Map<String, dynamic> toJson() => _$DashboardStatsModelToJson(this);
}
