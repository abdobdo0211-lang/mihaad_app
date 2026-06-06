import 'package:json_annotation/json_annotation.dart';

part 'admin_model.g.dart';

@JsonSerializable()
class AdminModel {
  const AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.permissions = const [],
    this.phone,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) =>
      _$AdminModelFromJson(json);

  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> permissions;
  final String? phone;
  final String? photoUrl;
  final String? createdAt;
  final String? updatedAt;

  Map<String, dynamic> toJson() => _$AdminModelToJson(this);

  Map<String, dynamic> toLegacyMap() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'permissions': permissions,
    'phone': phone,
    'photoUrl': photoUrl,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
