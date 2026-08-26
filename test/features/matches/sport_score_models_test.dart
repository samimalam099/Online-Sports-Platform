import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/matches/domain/entities/match_score.dart';

void main() {
  group('SportScore Models Tests', () {
    test('CricketScore computes home, away, and status summaries correctly',
        () {
      const score = CricketScore(
        homeRuns: 145,
        homeWickets: 7,
        homeOvers: 20.0,
        awayRuns: 146,
        awayWickets: 6,
        awayOvers: 19.3,
        summaryText: 'Demo Strikers won by 4 wickets',
      );

      expect(score.homeSummary, equals('145/7 (20.0 ov)'));
      expect(score.awaySummary, equals('146/6 (19.3 ov)'));
      expect(
          score.matchStatusSummary, equals('Demo Strikers won by 4 wickets'));
      expect(score.toJson()['type'], equals('cricket'));
    });

    test('FootballScore computes summaries correctly', () {
      const score = FootballScore(
        homeGoals: 2,
        awayGoals: 1,
        matchMinute: 88,
      );

      expect(score.homeSummary, equals('2'));
      expect(score.awaySummary, equals('1'));
      expect(score.matchStatusSummary, equals('88\''));
      expect(score.toJson()['type'], equals('football'));
    });

    test('TennisScore computes set summaries correctly', () {
      const score = TennisScore(
        setScores: ['6-4', '3-6', '7-5'],
      );

      expect(score.homeSummary, equals('6 3 7'));
      expect(score.awaySummary, equals('4 6 5'));
      expect(score.matchStatusSummary, equals('6-4, 3-6, 7-5'));
      expect(score.toJson()['type'], equals('tennis'));
    });

    test('BasketballScore computes quarter summaries correctly', () {
      const score = BasketballScore(
        homeQuarterScores: [24, 28, 22, 30],
        awayQuarterScores: [20, 25, 26, 28],
        totalHomePoints: 104,
        totalAwayPoints: 99,
      );

      expect(score.homeSummary, equals('104'));
      expect(score.awaySummary, equals('99'));
      expect(score.matchStatusSummary, equals('Total: 104 - 99'));
      expect(score.toJson()['type'], equals('basketball'));
    });
  });
}
