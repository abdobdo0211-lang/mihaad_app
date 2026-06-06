// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_record_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceRecordModel _$AttendanceRecordModelFromJson(
  Map<String, dynamic> json,
) => AttendanceRecordModel(
  id: json['id'] as String,
  personId: json['personId'] as String,
  personName: json['personName'] as String,
  kind: json['kind'] as String,
  status: json['status'] as String,
  checkInAt: json['checkInAt'] == null
      ? null
      : DateTime.parse(json['checkInAt'] as String),
  checkOutAt: json['checkOutAt'] == null
      ? null
      : DateTime.parse(json['checkOutAt'] as String),
  pickupVerifiedBy: json['pickupVerifiedBy'] as String?,
  late: json['late'] as bool? ?? false,
);

Map<String, dynamic> _$AttendanceRecordModelToJson(
  AttendanceRecordModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'personId': instance.personId,
  'personName': instance.personName,
  'kind': instance.kind,
  'status': instance.status,
  'checkInAt': instance.checkInAt?.toIso8601String(),
  'checkOutAt': instance.checkOutAt?.toIso8601String(),
  'pickupVerifiedBy': instance.pickupVerifiedBy,
  'late': instance.late,
};
