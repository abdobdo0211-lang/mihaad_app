import 'package:json_annotation/json_annotation.dart';

part 'subscription_model.g.dart';

@JsonSerializable()
class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.childId,
    required this.childName,
    required this.totalAmount,
    this.type = 'MONTHLY',
    this.status = 'ACTIVE',
    this.endDate,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);

  final String id;
  final String childId;
  final String childName;
  final num totalAmount;
  final String type;
  final String status;
  final DateTime? endDate;

  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);
}
