// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SectionModel _$SectionModelFromJson(Map<String, dynamic> json) => SectionModel(
  id: json['id'] as String,
  name: json['name'] as String,
  capacity: (json['capacity'] as num?)?.toInt() ?? 0,
  childrenCount: (json['childrenCount'] as num?)?.toInt() ?? 0,
  teacherName: json['teacherName'] as String?,
);

Map<String, dynamic> _$SectionModelToJson(SectionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'capacity': instance.capacity,
      'childrenCount': instance.childrenCount,
      'teacherName': instance.teacherName,
    };
