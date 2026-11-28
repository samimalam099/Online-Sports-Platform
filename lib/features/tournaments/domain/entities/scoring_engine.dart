import 'match_score.dart';

abstract class ScoringAdapter {
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  });

  String formatSummary(MatchScore score);
}

class CricketScoringAdapter implements ScoringAdapter {
  @override
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  }) {
    final runs = eventMetadata['runs'] as int? ?? 0;
    final isWicket =
        eventType == 'wicket' || (eventMetadata['isWicket'] as bool? ?? false);

    final parts = currentScore.awayScoreText.split('/');
    int currentRuns = int.tryParse(parts.first) ?? 142;
    int currentWickets =
        parts.length > 1 ? (int.tryParse(parts[1].split(' ').first) ?? 8) : 8;

    currentRuns += runs;
    if (isWicket) currentWickets += 1;

    return MatchScore(
      matchId: currentScore.matchId,
      sportId: 'cricket',
      homeScoreText: currentScore.homeScoreText,
      awayScoreText: '$currentRuns/$currentWickets (19.4)',
      currentStatusText: 'Live: Target 186 runs',
      homePoints: currentScore.homePoints,
      awayPoints: currentScore.awayPoints,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String formatSummary(MatchScore score) {
    return '${score.homeScoreText} vs ${score.awayScoreText}';
  }
}

class FootballScoringAdapter implements ScoringAdapter {
  @override
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  }) {
    final isHomeGoal = eventMetadata['isHome'] as bool? ?? true;
    int home = currentScore.homePoints;
    int away = currentScore.awayPoints;

    if (eventType == 'goal') {
      if (isHomeGoal) {
        home += 1;
      } else {
        away += 1;
      }
    }

    return MatchScore(
      matchId: currentScore.matchId,
      sportId: 'football',
      homeScoreText: '$home',
      awayScoreText: '$away',
      currentStatusText: "2nd Half 75'",
      homePoints: home,
      awayPoints: away,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String formatSummary(MatchScore score) {
    return 'Full Time: ${score.homePoints} - ${score.awayPoints}';
  }
}

class TennisScoringAdapter implements ScoringAdapter {
  @override
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  }) {
    return MatchScore(
      matchId: currentScore.matchId,
      sportId: 'tennis',
      homeScoreText: '6 - 4, 4 - 6, 6 - 3',
      awayScoreText: '4 - 6, 6 - 4, 3 - 6',
      currentStatusText: 'Match Complete',
      homePoints: 2,
      awayPoints: 1,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String formatSummary(MatchScore score) {
    return 'Sets: 2 - 1';
  }
}

class BadmintonScoringAdapter implements ScoringAdapter {
  @override
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  }) {
    return MatchScore(
      matchId: currentScore.matchId,
      sportId: 'badminton',
      homeScoreText: '21 - 18, 21 - 15',
      awayScoreText: '18 - 21, 15 - 21',
      currentStatusText: 'Match Complete',
      homePoints: 2,
      awayPoints: 0,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String formatSummary(MatchScore score) {
    return 'Sets: 2 - 0 (21-18, 21-15)';
  }
}

class BasketballScoringAdapter implements ScoringAdapter {
  @override
  MatchScore recordScore({
    required MatchScore currentScore,
    required String eventType,
    required Map<String, dynamic> eventMetadata,
  }) {
    return MatchScore(
      matchId: currentScore.matchId,
      sportId: 'basketball',
      homeScoreText: '88',
      awayScoreText: '82',
      currentStatusText: 'Q4 02:15',
      homePoints: 88,
      awayPoints: 82,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String formatSummary(MatchScore score) {
    return 'Points: 88 - 82';
  }
}

class ScoringEngine {
  static ScoringAdapter getAdapter(String sportId) {
    switch (sportId.toLowerCase()) {
      case 'cricket':
        return CricketScoringAdapter();
      case 'football':
        return FootballScoringAdapter();
      case 'tennis':
        return TennisScoringAdapter();
      case 'badminton':
        return BadmintonScoringAdapter();
      case 'basketball':
        return BasketballScoringAdapter();
      default:
        return FootballScoringAdapter();
    }
  }
}
