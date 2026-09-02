class MatchScore {
  final String matchId;
  final String sportId;
  final String homeScoreText; // e.g. "185/4 (20.0)" or "3 - 1"
  final String awayScoreText; // e.g. "180/8 (19.4)" or "2 - 3"
  final String
      currentStatusText; // e.g. "Over 19.4: 6 runs required off 2 balls" or "2nd Half 78'"
  final int homePoints;
  final int awayPoints;
  final String winnerId;
  final Map<String, dynamic> metadata;
  final DateTime? lastUpdated;

  const MatchScore({
    required this.matchId,
    required this.sportId,
    required this.homeScoreText,
    required this.awayScoreText,
    this.currentStatusText = 'Match Live',
    this.homePoints = 0,
    this.awayPoints = 0,
    this.winnerId = '',
    this.metadata = const {},
    this.lastUpdated,
  });

  bool get isCompleted =>
      winnerId.isNotEmpty || currentStatusText.toLowerCase().contains('final');
}
