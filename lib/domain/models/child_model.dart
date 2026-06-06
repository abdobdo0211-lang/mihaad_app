import 'package:json_annotation/json_annotation.dart';

part 'child_model.g.dart';

@JsonSerializable()
class ChildModel {
  const ChildModel({
    required this.id,
    required this.name,
    this.guardianName,
    this.guardianPhone,
    this.sectionName,
    this.status = 'ACTIVE',
    this.photoUrl,
    this.medicalNotes,
    this.emergencyContacts = const [],
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) =>
      _$ChildModelFromJson(json);

  final String id;
  final String name;
  final String? guardianName;
  final String? guardianPhone;
  final String? sectionName;
  final String status;
  final String? photoUrl;
  final String? medicalNotes;
  final List<String> emergencyContacts;

  Map<String, dynamic> toJson() => _$ChildModelToJson(this);

  Map<String, dynamic> toLegacyMap() => {
    'id': id,
    'name': name,
    'guardianName': guardianName,
    'guardianPhone': guardianPhone,
    'section': {'name': sectionName ?? 'بدون فصل'},
    'status': status,
    'photoUrl': photoUrl,
    'medicalNotes': medicalNotes,
    'emergencyContacts': emergencyContacts,
  };
}
