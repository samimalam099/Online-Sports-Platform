class SportCompetitionConfig {
  final String sportId;
  final String scoringType; // runs_wickets, goals, sets_games, points
  final int matchDurationMinutes;
  final int teamSize;
  final int minPlayersPerTeam;
  final int maxPlayersPerTeam;
  final int pointsForWin;
  final int pointsForDraw;
  final int pointsForLoss;
  final List<String>
      tieBreakRules; // points, scoreDifference, headToHead, scoreFor

  const SportCompetitionConfig({
    required this.sportId,
    required this.scoringType,
    required this.matchDurationMinutes,
    required this.teamSize,
    required this.minPlayersPerTeam,
    required this.maxPlayersPerTeam,
    this.pointsForWin = 3,
    this.pointsForDraw = 1,
    this.pointsForLoss = 0,
    this.tieBreakRules = const ['points', 'scoreDifference', 'headToHead'],
  });
}
