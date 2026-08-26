class TournamentTeam {
  final String id;
  final String tournamentId;
  final String name;
  final String captainId;
  final String? logo;
  final String status; // active, registered, withdrawn
  final DateTime createdAt;

  const TournamentTeam({
    required this.id,
    required this.tournamentId,
    required this.name,
    required this.captainId,
    this.logo,
    this.status = 'active',
    required this.createdAt,
  });
}
