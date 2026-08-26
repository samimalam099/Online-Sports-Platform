class AuditLog {
  final String id;
  final String actorUserId;
  final String
      action; // e.g. "Coach Verified", "Tournament Cancelled", "User Suspended"
  final String entityType;
  final String entityId;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final DateTime timestamp;
  final String? ipMetadata;
  final String reason;

  const AuditLog({
    required this.id,
    required this.actorUserId,
    required this.action,
    required this.entityType,
    required this.entityId,
    this.before,
    this.after,
    required this.timestamp,
    this.ipMetadata,
    required this.reason,
  });
}
