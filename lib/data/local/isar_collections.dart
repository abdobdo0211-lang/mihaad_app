import 'package:isar/isar.dart';

part 'isar_collections.g.dart';

@collection
class CacheRecordEntity {
  Id id = Isar.autoIncrement;

  @Index(composite: [CompositeIndex('remoteId')], unique: true, replace: true)
  late String collection;

  late String remoteId;
  late String payload;
  late DateTime updatedAt;
  bool dirty = false;
}

@collection
class PendingSyncOperationEntity {
  Id id = Isar.autoIncrement;

  @Index()
  late String collection;

  late String method;
  late String path;
  late String payload;
  late DateTime createdAt;
  int attempts = 0;
  String? lastError;
}
