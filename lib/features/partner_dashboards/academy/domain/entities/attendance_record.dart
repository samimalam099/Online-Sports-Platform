enum AttendanceStatus {
  present,
  absent,
  late,
  excused,
}

class AttendanceRecord {
  final String id;
  final String academyId;
  final String batchId;
  final String playerId;
  final String sessionId;
  final AttendanceStatus status;
  final DateTime markedAt;
  final String markedBy;

  const AttendanceRecord({
    required this.id,
    required this.academyId,
    required this.batchId,
    required this.playerId,
    required this.sessionId,
    required this.status,
    required this.markedAt,
    required this.markedBy,
  });

  AttendanceRecord copyWith({
    String? id,
    String? academyId,
    String? batchId,
    String? playerId,
    String? sessionId,
    AttendanceStatus? status,
    DateTime? markedAt,
    String? markedBy,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      academyId: academyId ?? this.academyId,
      batchId: batchId ?? this.batchId,
      playerId: playerId ?? this.playerId,
      sessionId: sessionId ?? this.sessionId,
      status: status ?? this.status,
      markedAt: markedAt ?? this.markedAt,
      markedBy: markedBy ?? this.markedBy,
    );
  }
}
