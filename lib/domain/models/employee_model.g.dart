// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeModel _$EmployeeModelFromJson(Map<String, dynamic> json) =>
    EmployeeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      jobTitle: json['jobTitle'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      salary: json['salary'] as num?,
    );

Map<String, dynamic> _$EmployeeModelToJson(EmployeeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'jobTitle': instance.jobTitle,
      'status': instance.status,
      'salary': instance.salary,
    };
