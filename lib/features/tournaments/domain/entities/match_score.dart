class MatchScore {
  final String matchId;
  final String sportId;
  final String homeScoreText; // e.g. "185/4 (20.0)" or "3"
  final String awayScoreText; // e.g. "180/8 (20.0)" or "1"
  final Map<String, dynamic> metadata;

  const MatchScore({
    required this.matchId,
    required this.sportId,
    required this.homeScoreText,
    required this.awayScoreText,
    this.metadata = const {},
  });
}
