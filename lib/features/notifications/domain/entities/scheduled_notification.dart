class ScheduledNotification {
  final String id;
  final String userId;
  final String eventType;
  final DateTime scheduledFor;
  final Map<String, dynamic> payload;
  final String status; // pending, sent, cancelled

  const ScheduledNotification({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.scheduledFor,
    required this.payload,
    this.status = 'pending',
  });
}
