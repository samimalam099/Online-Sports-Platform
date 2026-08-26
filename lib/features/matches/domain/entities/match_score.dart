abstract class MatchScore {
  final String sportId;

  const MatchScore({required this.sportId});

  String get homeSummary;
  String get awaySummary;
  String get matchStatusSummary;

  Map<String, dynamic> toJson();
}

class CricketScore extends MatchScore {
  final int homeRuns;
  final int homeWickets;
  final double homeOvers;
  final int awayRuns;
  final int awayWickets;
  final double awayOvers;
  final int currentInnings;
  final int? targetRuns;
  final String summaryText;

  const CricketScore({
    required this.homeRuns,
    required this.homeWickets,
    required this.homeOvers,
    required this.awayRuns,
    required this.awayWickets,
    required this.awayOvers,
    this.currentInnings = 1,
    this.targetRuns,
    this.summaryText = '',
  }) : super(sportId: 'cricket');

  @override
  String get homeSummary => '$homeRuns/$homeWickets ($homeOvers ov)';

  @override
  String get awaySummary => '$awayRuns/$awayWickets ($awayOvers ov)';

  @override
  String get matchStatusSummary => summaryText.isNotEmpty
      ? summaryText
      : (targetRuns != null
          ? 'Target: $targetRuns runs'
          : 'Innings $currentInnings in progress');

  @override
  Map<String, dynamic> toJson() => {
        'type': 'cricket',
        'homeRuns': homeRuns,
        'homeWickets': homeWickets,
        'homeOvers': homeOvers,
        'awayRuns': awayRuns,
        'awayWickets': awayWickets,
        'awayOvers': awayOvers,
        'currentInnings': currentInnings,
        'targetRuns': targetRuns,
        'summaryText': summaryText,
      };
}

class FootballScore extends MatchScore {
  final int homeGoals;
  final int awayGoals;
  final int? halftimeHomeGoals;
  final int? halftimeAwayGoals;
  final int? matchMinute;

  const FootballScore({
    required this.homeGoals,
    required this.awayGoals,
    this.halftimeHomeGoals,
    this.halftimeAwayGoals,
    this.matchMinute,
  }) : super(sportId: 'football');

  @override
  String get homeSummary => '$homeGoals';

  @override
  String get awaySummary => '$awayGoals';

  @override
  String get matchStatusSummary => matchMinute != null
      ? '$matchMinute\''
      : (halftimeHomeGoals != null
          ? 'HT ($halftimeHomeGoals - $halftimeAwayGoals)'
          : 'FT');

  @override
  Map<String, dynamic> toJson() => {
        'type': 'football',
        'homeGoals': homeGoals,
        'awayGoals': awayGoals,
        'halftimeHomeGoals': halftimeHomeGoals,
        'halftimeAwayGoals': halftimeAwayGoals,
        'matchMinute': matchMinute,
      };
}

class TennisScore extends MatchScore {
  final List<String> setScores;
  final String? currentSetGames;
  final String? currentPoints;

  const TennisScore({
    required this.setScores,
    this.currentSetGames,
    this.currentPoints,
  }) : super(sportId: 'tennis');

  @override
  String get homeSummary => setScores.map((s) => s.split('-').first).join(' ');

  @override
  String get awaySummary => setScores.map((s) => s.split('-').last).join(' ');

  @override
  String get matchStatusSummary => setScores.join(', ');

  @override
  Map<String, dynamic> toJson() => {
        'type': 'tennis',
        'setScores': setScores,
        'currentSetGames': currentSetGames,
        'currentPoints': currentPoints,
      };
}

class BasketballScore extends MatchScore {
  final List<int> homeQuarterScores;
  final List<int> awayQuarterScores;
  final int totalHomePoints;
  final int totalAwayPoints;

  const BasketballScore({
    required this.homeQuarterScores,
    required this.awayQuarterScores,
    required this.totalHomePoints,
    required this.totalAwayPoints,
  }) : super(sportId: 'basketball');

  @override
  String get homeSummary => '$totalHomePoints';

  @override
  String get awaySummary => '$totalAwayPoints';

  @override
  String get matchStatusSummary => 'Total: $totalHomePoints - $totalAwayPoints';

  @override
  Map<String, dynamic> toJson() => {
        'type': 'basketball',
        'homeQuarterScores': homeQuarterScores,
        'awayQuarterScores': awayQuarterScores,
        'totalHomePoints': totalHomePoints,
        'totalAwayPoints': totalAwayPoints,
      };
}

class GenericScore extends MatchScore {
  final String homeScoreText;
  final String awayScoreText;
  final String statusSummaryText;

  const GenericScore({
    required super.sportId,
    required this.homeScoreText,
    required this.awayScoreText,
    required this.statusSummaryText,
  });

  @override
  String get homeSummary => homeScoreText;

  @override
  String get awaySummary => awayScoreText;

  @override
  String get matchStatusSummary => statusSummaryText;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'generic',
        'sportId': sportId,
        'homeScoreText': homeScoreText,
        'awayScoreText': awayScoreText,
        'statusSummaryText': statusSummaryText,
      };
}
