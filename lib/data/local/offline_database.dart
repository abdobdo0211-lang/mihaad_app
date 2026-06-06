import 'dart:convert';

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/logging/app_logger.dart';
import 'isar_collections.dart';

class OfflineDatabase {
  OfflineDatabase._(this._isar);

  final Isar _isar;

  static Future<OfflineDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final isar = await Isar.open(
      [CacheRecordEntitySchema, PendingSyncOperationEntitySchema],
      directory: dir.path,
      name: 'mihaad_offline',
    );
    return OfflineDatabase._(isar);
  }

  Future<void> cacheJson({
    required String collection,
    required String remoteId,
    required Map<String, dynamic> payload,
    bool dirty = false,
  }) async {
    final entity = CacheRecordEntity()
      ..collection = collection
      ..remoteId = remoteId
      ..payload = jsonEncode(payload)
      ..updatedAt = DateTime.now()
      ..dirty = dirty;

    await _isar.writeTxn(() => _isar.cacheRecordEntitys.put(entity));
  }

  Future<List<Map<String, dynamic>>> readCollection(String collection) async {
    final rows = await _isar.cacheRecordEntitys
        .filter()
        .collectionEqualTo(collection)
        .sortByUpdatedAtDesc()
        .findAll();
    return rows
        .map((row) => jsonDecode(row.payload))
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<void> enqueue({
    required String collection,
    required String method,
    required String path,
    required Map<String, dynamic> payload,
  }) async {
    final entity = PendingSyncOperationEntity()
      ..collection = collection
      ..method = method
      ..path = path
      ..payload = jsonEncode(payload)
      ..createdAt = DateTime.now();
    await _isar.writeTxn(() => _isar.pendingSyncOperationEntitys.put(entity));
  }

  Future<List<PendingSyncOperationEntity>> pendingOperations() {
    return _isar.pendingSyncOperationEntitys
        .where()
        .sortByCreatedAt()
        .findAll();
  }

  Future<void> markSynced(Id id) async {
    await _isar.writeTxn(() => _isar.pendingSyncOperationEntitys.delete(id));
  }

  Future<void> markFailed(Id id, Object error) async {
    final operation = await _isar.pendingSyncOperationEntitys.get(id);
    if (operation == null) return;
    operation
      ..attempts += 1
      ..lastError = error.toString();
    await _isar.writeTxn(
      () => _isar.pendingSyncOperationEntitys.put(operation),
    );
    AppLogger.warning('Pending sync operation failed', {
      'id': id,
      'path': operation.path,
      'attempts': operation.attempts,
      'error': operation.lastError,
    });
  }
}
