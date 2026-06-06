// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionModel _$SubscriptionModelFromJson(Map<String, dynamic> json) =>
    SubscriptionModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      childName: json['childName'] as String,
      totalAmount: json['totalAmount'] as num,
      type: json['type'] as String? ?? 'MONTHLY',
      status: json['status'] as String? ?? 'ACTIVE',
      endDate: json['endDate'] == null
          ? null
          : DateTime.parse(json['endDate'] as String),
    );

Map<String, dynamic> _$SubscriptionModelToJson(SubscriptionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'childId': instance.childId,
      'childName': instance.childName,
      'totalAmount': instance.totalAmount,
      'type': instance.type,
      'status': instance.status,
      'endDate': instance.endDate?.toIso8601String(),
    };
