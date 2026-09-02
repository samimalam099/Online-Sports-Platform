class SportsStats {
  final String userId;
  final int matchesPlayed;
  final int wins;
  final int trainingSessionsCount;
  final int tournamentsCount;
  final int videoAnalysesCount;
  final double hoursPlayed;

  const SportsStats({
    required this.userId,
    this.matchesPlayed = 0,
    this.wins = 0,
    this.trainingSessionsCount = 0,
    this.tournamentsCount = 0,
    this.videoAnalysesCount = 0,
    this.hoursPlayed = 0.0,
  });

  double get winRatePercent =>
      matchesPlayed > 0 ? ((wins / matchesPlayed) * 100).roundToDouble() : 0.0;
}
