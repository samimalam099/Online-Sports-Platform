class TournamentFixture {
  final String id;
  final String tournamentId;
  final int round;
  final String matchId;
  final String teamA;
  final String teamB;
  final DateTime scheduledAt;
  final String? venueId;
  final String status; // scheduled, live, completed, cancelled

  const TournamentFixture({
    required this.id,
    required this.tournamentId,
    required this.round,
    required this.matchId,
    required this.teamA,
    required this.teamB,
    required this.scheduledAt,
    this.venueId,
    this.status = 'scheduled',
  });
}
