import 'package:json_annotation/json_annotation.dart';

part 'attendance_record_model.g.dart';

@JsonSerializable()
class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.personId,
    required this.personName,
    required this.kind,
    required this.status,
    this.checkInAt,
    this.checkOutAt,
    this.pickupVerifiedBy,
    this.late = false,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRecordModelFromJson(json);

  final String id;
  final String personId;
  final String personName;
  final String kind;
  final String status;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final String? pickupVerifiedBy;
  final bool late;

  Map<String, dynamic> toJson() => _$AttendanceRecordModelToJson(this);
}
