import 'package:fitness_tracker/core/notifications/rest_timer_notification_service.dart';

class _StubRestTimerNotificationService implements RestTimerNotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> notifyRestFinished() async {}

  @override
  Future<void> cancelAll() async {}
}

RestTimerNotificationService createRestTimerNotificationService() =>
    _StubRestTimerNotificationService();
