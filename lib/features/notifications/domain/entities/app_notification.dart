import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';

class AppNotification {
  final String id;
  final String userId;
  final String? eventId;
  final NotificationType type;
  final NotificationCategory category;
  final String title;
  final String body;
  final String? image;
  final NotificationPriority priority;
  final bool isRead;
  final NotificationStatus status;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? deepLink;
  final Map<String, dynamic> metadata;
  final String? groupId;

  const AppNotification({
    required this.id,
    required this.userId,
    this.eventId,
    required this.type,
    this.category = NotificationCategory.system,
    required this.title,
    required this.body,
    this.image,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    this.status = NotificationStatus.unread,
    required this.createdAt,
    this.readAt,
    this.deepLink,
    this.metadata = const {},
    this.groupId,
  });

  bool matchesDashboardScope({
    required Set<NotificationCategory> allowedCategories,
    bool allowSystemKeywords = true,
  }) {
    if (allowedCategories.contains(category)) return true;
    if (allowedCategories.contains(NotificationCategory.booking) &&
        type == NotificationType.venue) {
      return true;
    }
    if (!allowSystemKeywords) return false;
    final text = '$title $body'.toLowerCase();
    if (allowedCategories.contains(NotificationCategory.tournament) ||
        allowedCategories.contains(NotificationCategory.match)) {
      if (RegExp(r'\b(tournament|event|team|fixture|match|score|squad|registration|organizer|standings|points table)\b')
          .hasMatch(text)) {
        return true;
      }
    }
    if (allowedCategories.contains(NotificationCategory.booking)) {
      if (RegExp(r'\b(ground|turf|slot|booking|venue|court|pitch)\b')
          .hasMatch(text)) {
        return true;
      }
    }
    if (allowedCategories.contains(NotificationCategory.academy) ||
        allowedCategories.contains(NotificationCategory.coach)) {
      if (RegExp(r'\b(academy|batch|student|admission|coach|enrollment|training)\b')
          .hasMatch(text)) {
        return true;
      }
    }
    return false;
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    String? eventId,
    NotificationType? type,
    NotificationCategory? category,
    String? title,
    String? body,
    String? image,
    NotificationPriority? priority,
    bool? isRead,
    NotificationStatus? status,
    DateTime? createdAt,
    DateTime? readAt,
    String? deepLink,
    Map<String, dynamic>? metadata,
    String? groupId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      type: type ?? this.type,
      category: category ?? this.category,
      title: title ?? this.title,
      body: body ?? this.body,
      image: image ?? this.image,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      deepLink: deepLink ?? this.deepLink,
      metadata: metadata ?? this.metadata,
      groupId: groupId ?? this.groupId,
    );
  }
}
