class UserModerationAction {
  final String id;
  final String userId;
  final String action; // e.g. "suspend", "reactivate", "deactivate"
  final String reason;
  final String performedBy;
  final DateTime createdAt;

  const UserModerationAction({
    required this.id,
    required this.userId,
    required this.action,
    required this.reason,
    required this.performedBy,
    required this.createdAt,
  });
}
