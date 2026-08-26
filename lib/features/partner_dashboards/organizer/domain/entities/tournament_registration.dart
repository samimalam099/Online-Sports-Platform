enum TournamentRegistrationStatus {
  pending,
  approved,
  rejected,
  withdrawn,
}

class TournamentRegistration {
  final String id;
  final String tournamentId;
  final String? userId;
  final String? teamId;
  final String registrantName;
  final TournamentRegistrationStatus status;
  final String paymentStatus;
  final DateTime createdAt;

  const TournamentRegistration({
    required this.id,
    required this.tournamentId,
    this.userId,
    this.teamId,
    required this.registrantName,
    this.status = TournamentRegistrationStatus.pending,
    this.paymentStatus = 'paid',
    required this.createdAt,
  });

  TournamentRegistration copyWith({
    String? id,
    String? tournamentId,
    String? userId,
    String? teamId,
    String? registrantName,
    TournamentRegistrationStatus? status,
    String? paymentStatus,
    DateTime? createdAt,
  }) {
    return TournamentRegistration(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      userId: userId ?? this.userId,
      teamId: teamId ?? this.teamId,
      registrantName: registrantName ?? this.registrantName,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
