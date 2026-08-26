import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/entities/notification_preference.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_local_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource _dataSource;

  NotificationRepositoryImpl(this._dataSource);

  @override
  Future<List<AppNotification>> getNotifications({
    required String userId,
    NotificationType? type,
    int page = 1,
    int pageSize = 20,
  }) {
    return _dataSource.getNotifications(userId: userId, type: type);
  }

  @override
  Future<int> getUnreadCount(String userId) {
    return _dataSource.getUnreadCount(userId);
  }

  @override
  Future<void> markRead(
      {required String userId, required String notificationId}) {
    return _dataSource.markRead(userId: userId, notificationId: notificationId);
  }

  @override
  Future<void> markAllRead(String userId) {
    return _dataSource.markAllRead(userId);
  }

  @override
  Future<void> archiveNotification({
    required String userId,
    required String notificationId,
  }) {
    return _dataSource.archiveNotification(
      userId: userId,
      notificationId: notificationId,
    );
  }

  @override
  Future<AppNotification?> publishNotificationEvent(NotificationEvent event) {
    return _dataSource.publishNotificationEvent(event);
  }

  @override
  Future<NotificationPreference> getPreferences(String userId) {
    return _dataSource.getPreferences(userId);
  }

  @override
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preferences) {
    return _dataSource.updatePreferences(preferences);
  }
}
