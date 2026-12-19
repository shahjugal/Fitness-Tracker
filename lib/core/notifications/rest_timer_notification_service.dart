abstract interface class RestTimerNotificationService {
  Future<void> initialize();
  Future<void> notifyRestFinished();
  Future<void> cancelAll();
}
