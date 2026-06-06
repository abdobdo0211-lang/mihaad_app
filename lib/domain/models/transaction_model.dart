import 'package:json_annotation/json_annotation.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    this.type = 'INCOME',
    this.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);

  final String id;
  final String title;
  final num amount;
  final String type;
  final DateTime? date;

  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);
}
