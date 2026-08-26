enum AttendanceStatus {
  present,
  absent,
  late,
  excused,
}

class AttendanceRecord {
  final String id;
  final String playerId;
  final String batchId;
  final String sessionId;
  final AttendanceStatus status;
  final String markedBy;
  final DateTime markedAt;

  const AttendanceRecord({
    required this.id,
    required this.playerId,
    required this.batchId,
    required this.sessionId,
    required this.status,
    required this.markedBy,
    required this.markedAt,
  });
}
