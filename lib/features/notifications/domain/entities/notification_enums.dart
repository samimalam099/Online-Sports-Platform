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
