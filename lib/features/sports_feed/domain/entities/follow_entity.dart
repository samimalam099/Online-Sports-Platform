class FollowEntity {
  final String userId;
  final String entityType; // match, tournament, team, academy, coach, sport
  final String entityId;
  final DateTime createdAt;

  const FollowEntity({
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.createdAt,
  });
}
