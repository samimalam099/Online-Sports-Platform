class MatchFollow {
  final String id;
  final String userId;
  final String matchId;
  final DateTime createdAt;

  const MatchFollow({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.createdAt,
  });
}

class TournamentFollow {
  final String id;
  final String userId;
  final String tournamentId;
  final DateTime createdAt;

  const TournamentFollow({
    required this.id,
    required this.userId,
    required this.tournamentId,
    required this.createdAt,
  });
}

class AcademyFollow {
  final String id;
  final String userId;
  final String academyId;
  final DateTime createdAt;

  const AcademyFollow({
    required this.id,
    required this.userId,
    required this.academyId,
    required this.createdAt,
  });
}
