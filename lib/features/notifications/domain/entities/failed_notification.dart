import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';

class FailedNotification {
  final String id;
  final String notificationId;
  final String error;
  final int attemptCount;
  final DateTime lastAttemptAt;
  final FailedNotificationStatus status;

  const FailedNotification({
    required this.id,
    required this.notificationId,
    required this.error,
    required this.attemptCount,
    required this.lastAttemptAt,
    this.status = FailedNotificationStatus.retrying,
  });
}
