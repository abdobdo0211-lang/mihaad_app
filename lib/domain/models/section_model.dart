import 'package:json_annotation/json_annotation.dart';

part 'section_model.g.dart';

@JsonSerializable()
class SectionModel {
  const SectionModel({
    required this.id,
    required this.name,
    this.capacity = 0,
    this.childrenCount = 0,
    this.teacherName,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) =>
      _$SectionModelFromJson(json);

  final String id;
  final String name;
  final int capacity;
  final int childrenCount;
  final String? teacherName;

  Map<String, dynamic> toJson() => _$SectionModelToJson(this);
}
