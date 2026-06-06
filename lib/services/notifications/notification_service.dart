import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/logging/app_logger.dart';

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  Future<void> initialize() async {
    try {
      await _messaging.requestPermission();
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
          windows: WindowsInitializationSettings(
            appName: 'Mihaad',
            appUserModelId: 'com.mihaad.app',
            guid: '4B11D60B-7567-46AA-B2DA-39A76708E21E',
          ),
        ),
      );
      FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    } catch (error, stackTrace) {
      AppLogger.error('Notification initialization failed', error, stackTrace);
    }
  }

  Future<String?> fcmToken() => _messaging.getToken();

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'mihaad_admin',
          'إشعارات الإدارة',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
