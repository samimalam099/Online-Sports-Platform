import '../entities/app_notification.dart';
import '../entities/notification_enums.dart';

abstract class PushNotificationService {
  Future<void> initialize();
  Future<PushPermissionStatus> requestPermission();
  Future<String?> getToken();
  Future<void> handleNotification(AppNotification notification);
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Stream<AppNotification> get notificationStream;
}
