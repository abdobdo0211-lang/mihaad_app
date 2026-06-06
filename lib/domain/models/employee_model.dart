import 'package:json_annotation/json_annotation.dart';

part 'employee_model.g.dart';

@JsonSerializable()
class EmployeeModel {
  const EmployeeModel({
    required this.id,
    required this.name,
    this.jobTitle,
    this.status = 'ACTIVE',
    this.salary,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeModelFromJson(json);

  final String id;
  final String name;
  final String? jobTitle;
  final String status;
  final num? salary;

  Map<String, dynamic> toJson() => _$EmployeeModelToJson(this);
}
