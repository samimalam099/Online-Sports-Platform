class TournamentStanding {
  final String id;
  final String tournamentId;
  final String teamId;
  final String teamName;
  final String teamLogo;
  final int played;
  final int won;
  final int lost;
  final int drawn;
  final int points;
  final int scoreDifference;
  final double? netRunRate; // For Cricket

  const TournamentStanding({
    required this.id,
    required this.tournamentId,
    required this.teamId,
    required this.teamName,
    required this.teamLogo,
    required this.played,
    required this.won,
    required this.lost,
    required this.drawn,
    required this.points,
    required this.scoreDifference,
    this.netRunRate,
  });
}
