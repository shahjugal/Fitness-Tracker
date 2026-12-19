import 'package:fitness_tracker/core/notifications/rest_timer_notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class _IoRestTimerNotificationService implements RestTimerNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings: settings);
    } on Object {
      // Safe no-op in headless widget tests or environments without plugin channel.
    }
  }

  @override
  Future<void> notifyRestFinished() async {
    try {
      if (!_initialized) await initialize();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'rest_timer_channel',
          'Rest Timer',
          channelDescription: 'Alerts when workout rest timer finishes.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        id: 1001,
        title: 'Rest complete',
        body: 'Time for your next set!',
        notificationDetails: details,
      );
    } on Object {
      // Ignore notification errors in test/restricted environments.
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } on Object {
      // Ignore.
    }
  }
}

RestTimerNotificationService createRestTimerNotificationService() =>
    _IoRestTimerNotificationService();
