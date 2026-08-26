enum MembershipStatus {
  pending,
  active,
  paused,
  expired,
  cancelled,
}

class AcademyMembership {
  final String id;
  final String academyId;
  final String playerId;
  final String playerName;
  final String? batchId;
  final MembershipStatus status;
  final DateTime joinedAt;
  final DateTime? expiresAt;
  final String membershipType;

  const AcademyMembership({
    required this.id,
    required this.academyId,
    required this.playerId,
    required this.playerName,
    this.batchId,
    this.status = MembershipStatus.pending,
    required this.joinedAt,
    this.expiresAt,
    this.membershipType = 'Monthly Training',
  });

  AcademyMembership copyWith({
    String? id,
    String? academyId,
    String? playerId,
    String? playerName,
    String? batchId,
    MembershipStatus? status,
    DateTime? joinedAt,
    DateTime? expiresAt,
    String? membershipType,
  }) {
    return AcademyMembership(
      id: id ?? this.id,
      academyId: academyId ?? this.academyId,
      playerId: playerId ?? this.playerId,
      playerName: playerName ?? this.playerName,
      batchId: batchId ?? this.batchId,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      membershipType: membershipType ?? this.membershipType,
    );
  }
}
