class MatchResult {
  final String matchId;
  final String? winnerId;
  final String? loserId;
  final bool isDraw;
  final String scoreSummary;
  final DateTime completedAt;
  final String verifiedBy; // Official Scorer ID

  const MatchResult({
    required this.matchId,
    this.winnerId,
    this.loserId,
    this.isDraw = false,
    required this.scoreSummary,
    required this.completedAt,
    required this.verifiedBy,
  });
}
