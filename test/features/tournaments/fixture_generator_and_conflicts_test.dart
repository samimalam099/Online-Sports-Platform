import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/domain/entities/fixture_generator.dart';

void main() {
  group('Deterministic Fixture Generator & Conflict Tests', () {
    test('generateRoundRobin creates all paired matchups deterministically',
        () {
      final fixtures = FixtureGenerator.generateRoundRobin(
        competitionId: 'comp_101',
        participantIds: ['t1', 't2', 't3', 't4'],
        participantNames: ['Team A', 'Team B', 'Team C', 'Team D'],
        venueId: 'v1',
        venueName: 'SMS Stadium',
        startDate: DateTime.now(),
      );

      // N * (N-1) / 2 = 4 * 3 / 2 = 6 fixtures
      expect(fixtures.length, equals(6));
      expect(fixtures.first.homeParticipantName, equals('Team A'));
      expect(fixtures.first.awayParticipantName, equals('Team B'));
    });

    test('generateKnockout creates single elimination bracket rounds', () {
      final fixtures = FixtureGenerator.generateKnockout(
        competitionId: 'comp_101',
        participantIds: ['t1', 't2', 't3', 't4'],
        participantNames: ['Team A', 'Team B', 'Team C', 'Team D'],
        venueId: 'v1',
        venueName: 'SMS Stadium',
        startDate: DateTime.now(),
      );

      expect(fixtures.length, equals(2)); // Semi Finals
      expect(fixtures.first.round, equals('Semi Final'));
    });
  });
}
