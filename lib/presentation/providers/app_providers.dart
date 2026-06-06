import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_service.dart';
import '../../core/network/network_status.dart';
import '../../core/permissions/permissions.dart';
import '../../core/security/session_store.dart';
import '../../data/api_client.dart';
import '../../data/local/offline_database.dart';
import '../../data/local/offline_sync_service.dart';
import '../../data/remote/production_api_client.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/nursery_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/nursery_repository.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final networkStatusProvider = StreamProvider<NetworkStatus>((ref) {
  return ref.watch(connectivityServiceProvider).watch();
});

final productionApiClientProvider = Provider<ProductionApiClient>((ref) {
  final sessionStore = ref.watch(sessionStoreProvider);
  return ProductionApiClient(
    sessionStore: sessionStore,
    onUnauthorized: () => sessionStore.clear(),
  );
});

final legacyApiClientProvider = Provider<ApiClient>((ref) {
  final sessionStore = ref.watch(sessionStoreProvider);
  return ApiClient(
    sessionStore: sessionStore,
    api: ref.watch(productionApiClientProvider),
  );
});

final offlineDatabaseProvider = FutureProvider<OfflineDatabase>((ref) {
  return OfflineDatabase.open();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    api: ref.watch(productionApiClientProvider),
    sessionStore: ref.watch(sessionStoreProvider),
  );
});

final nurseryRepositoryProvider = FutureProvider<NurseryRepository>((
  ref,
) async {
  final database = await ref.watch(offlineDatabaseProvider.future);
  return NurseryRepositoryImpl(
    api: ref.watch(productionApiClientProvider),
    database: database,
  );
});

final offlineSyncServiceProvider = FutureProvider<OfflineSyncService>((
  ref,
) async {
  return OfflineSyncService(
    database: await ref.watch(offlineDatabaseProvider.future),
    api: ref.watch(productionApiClientProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

final currentRoleProvider = FutureProvider<UserRole>((ref) async {
  final session = await ref.watch(sessionStoreProvider).read();
  return PermissionPolicy.parseRole(session?.admin?.role);
});

final permissionProvider = Provider.family<bool, AppPermission>((
  ref,
  permission,
) {
  final role = ref.watch(currentRoleProvider).valueOrNull ?? UserRole.manager;
  return PermissionPolicy.can(role, permission);
});
