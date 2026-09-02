class RescheduleRequest {
  final String id;
  final String matchId;
  final String oldTime;
  final String newTime;
  final String reason;
  final String requestedBy;
  final String status; // pending, approved, rejected

  const RescheduleRequest({
    required this.id,
    required this.matchId,
    required this.oldTime,
    required this.newTime,
    required this.reason,
    required this.requestedBy,
    this.status = 'pending',
  });
}
