enum NotificationCategory {
  booking,
  academy,
  coach,
  tournament,
  match,
  marketplace,
  video,
  ai,
  system;

  String get label {
    switch (this) {
      case NotificationCategory.booking:
        return 'Venue Bookings';
      case NotificationCategory.academy:
        return 'Academy & Memberships';
      case NotificationCategory.coach:
        return 'Coaching Sessions';
      case NotificationCategory.tournament:
        return 'Tournaments';
      case NotificationCategory.match:
        return 'Live Matches';
      case NotificationCategory.marketplace:
        return 'Store & Orders';
      case NotificationCategory.video:
        return 'Video Analysis';
      case NotificationCategory.ai:
        return 'AI Assistant';
      case NotificationCategory.system:
        return 'System & Security';
    }
  }
}

enum NotificationChannel {
  push,
  inApp,
  realtime;

  String get label {
    switch (this) {
      case NotificationChannel.push:
        return 'Push Notification';
      case NotificationChannel.inApp:
        return 'In-App Center';
      case NotificationChannel.realtime:
        return 'Real-time Stream';
    }
  }
}

enum DevicePlatform {
  android,
  ios,
  web;

  String get label => name.toUpperCase();
}

enum DeviceTokenStatus {
  active,
  inactive;
}

enum SubscriptionType {
  match,
  tournament,
  academy;
}

enum FailedNotificationStatus {
  retrying,
  failed,
  resolved;
}

enum NotificationType {
  match,
  tournament,
  academy,
  coach,
  venue,
  booking,
  marketplace,
  videoAnalysis,
  system,
  sportsNews,
}

enum NotificationPriority {
  low,
  normal,
  high,
  critical,
}

enum NotificationStatus {
  unread,
  read,
  archived,
}

enum PushPermissionStatus {
  notRequested,
  granted,
  denied,
  restricted,
}
