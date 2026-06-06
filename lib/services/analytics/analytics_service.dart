import '../../core/logging/app_logger.dart';

class AnalyticsService {
  const AnalyticsService();

  void trackEvent(String name, [Map<String, Object?> params = const {}]) {
    AppLogger.info('Analytics event: $name', params);
  }

  void recordError(Object error, StackTrace stackTrace) {
    AppLogger.error('Recorded app error', error, stackTrace);
  }

  void audit(
    String action, {
    String? actorId,
    Map<String, Object?> data = const {},
  }) {
    AppLogger.info('Audit: $action', {'actorId': actorId, ...data});
  }
}
