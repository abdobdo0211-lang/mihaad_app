// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildModel _$ChildModelFromJson(Map<String, dynamic> json) => ChildModel(
  id: json['id'] as String,
  name: json['name'] as String,
  guardianName: json['guardianName'] as String?,
  guardianPhone: json['guardianPhone'] as String?,
  sectionName: json['sectionName'] as String?,
  status: json['status'] as String? ?? 'ACTIVE',
  photoUrl: json['photoUrl'] as String?,
  medicalNotes: json['medicalNotes'] as String?,
  emergencyContacts:
      (json['emergencyContacts'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ChildModelToJson(ChildModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'guardianName': instance.guardianName,
      'guardianPhone': instance.guardianPhone,
      'sectionName': instance.sectionName,
      'status': instance.status,
      'photoUrl': instance.photoUrl,
      'medicalNotes': instance.medicalNotes,
      'emergencyContacts': instance.emergencyContacts,
    };
