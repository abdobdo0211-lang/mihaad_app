// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardStatsModel _$DashboardStatsModelFromJson(Map<String, dynamic> json) =>
    DashboardStatsModel(
      childrenTotal: (json['childrenTotal'] as num).toInt(),
      childrenActive: (json['childrenActive'] as num).toInt(),
      todayPresent: (json['todayPresent'] as num).toInt(),
      todayAbsent: (json['todayAbsent'] as num).toInt(),
      attendanceRate: json['attendanceRate'] as num,
      monthlyRevenue: json['monthlyRevenue'] as num,
      monthlyExpense: json['monthlyExpense'] as num,
      expiringSubscriptions: (json['expiringSubscriptions'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardStatsModelToJson(
  DashboardStatsModel instance,
) => <String, dynamic>{
  'childrenTotal': instance.childrenTotal,
  'childrenActive': instance.childrenActive,
  'todayPresent': instance.todayPresent,
  'todayAbsent': instance.todayAbsent,
  'attendanceRate': instance.attendanceRate,
  'monthlyRevenue': instance.monthlyRevenue,
  'monthlyExpense': instance.monthlyExpense,
  'expiringSubscriptions': instance.expiringSubscriptions,
};
