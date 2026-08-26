import '../entities/app_notification.dart';
import '../entities/notification_enums.dart';
import '../entities/notification_preference.dart';

class NotificationEvent {
  final String eventId;
  final String eventType;
  final String userId;
  final String entityType;
  final String entityId;
  final String title;
  final String body;
  final String? deepLink;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  const NotificationEvent({
    required this.eventId,
    required this.eventType,
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.title,
    required this.body,
    this.deepLink,
    this.metadata = const {},
    required this.createdAt,
  });
}

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications({
    required String userId,
    NotificationType? type,
    int page = 1,
    int pageSize = 20,
  });

  Future<int> getUnreadCount(String userId);

  Future<void> markRead(
      {required String userId, required String notificationId});

  Future<void> markAllRead(String userId);

  Future<void> archiveNotification({
    required String userId,
    required String notificationId,
  });

  Future<AppNotification?> publishNotificationEvent(NotificationEvent event);

  Future<NotificationPreference> getPreferences(String userId);

  Future<NotificationPreference> updatePreferences(
      NotificationPreference preferences);
}
