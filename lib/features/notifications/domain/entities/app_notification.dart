import 'notification_enums.dart';

class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final String? image;
  final NotificationPriority priority;
  final bool isRead;
  final NotificationStatus status;
  final DateTime createdAt;
  final String? deepLink;
  final Map<String, dynamic> metadata;
  final String? groupId;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.image,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    this.status = NotificationStatus.unread,
    required this.createdAt,
    this.deepLink,
    this.metadata = const {},
    this.groupId,
  });

  AppNotification copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? body,
    String? image,
    NotificationPriority? priority,
    bool? isRead,
    NotificationStatus? status,
    DateTime? createdAt,
    String? deepLink,
    Map<String, dynamic>? metadata,
    String? groupId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      image: image ?? this.image,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      deepLink: deepLink ?? this.deepLink,
      metadata: metadata ?? this.metadata,
      groupId: groupId ?? this.groupId,
    );
  }
}
