import 'dart:convert';

import '../../core/logging/app_logger.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/network_status.dart';
import '../remote/production_api_client.dart';
import 'offline_database.dart';

class OfflineSyncService {
  OfflineSyncService({
    required OfflineDatabase database,
    required ProductionApiClient api,
    required ConnectivityService connectivity,
  }) : _database = database,
       _api = api,
       _connectivity = connectivity;

  final OfflineDatabase _database;
  final ProductionApiClient _api;
  final ConnectivityService _connectivity;

  Stream<NetworkStatus> get status => _connectivity.watch();

  Future<void> syncPending() async {
    if (await _connectivity.current() == NetworkStatus.offline) return;
    final operations = await _database.pendingOperations();
    if (operations.isEmpty) return;

    AppLogger.info('Syncing pending operations', {'count': operations.length});
    for (final operation in operations) {
      try {
        final payload =
            jsonDecode(operation.payload) as Map<String, dynamic>? ?? {};
        await _api.sendJson(operation.method, operation.path, body: payload);
        await _database.markSynced(operation.id);
      } catch (error, stackTrace) {
        AppLogger.error('Sync operation failed', error, stackTrace);
        await _database.markFailed(operation.id, error);
      }
    }
  }
}
