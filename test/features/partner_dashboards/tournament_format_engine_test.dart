import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/organizer/domain/entities/tournament_team.dart';
import 'package:sports_platform/features/partner_dashboards/organizer/domain/services/tournament_format_engine.dart';

void main() {
  group('TournamentFormatEngine Fixture Generation Tests', () {
    late TournamentFormatEngine engine;

    setUp(() {
      engine = TournamentFormatEngine();
    });

    test('generateRoundRobinFixtures creates all pairwise match combinations',
        () {
      final teams = [
        TournamentTeam(
            id: 't1',
            tournamentId: 'tourn_1',
            name: 'Team A',
            captainId: 'c1',
            createdAt: DateTime.now()),
        TournamentTeam(
            id: 't2',
            tournamentId: 'tourn_1',
            name: 'Team B',
            captainId: 'c2',
            createdAt: DateTime.now()),
        TournamentTeam(
            id: 't3',
            tournamentId: 'tourn_1',
            name: 'Team C',
            captainId: 'c3',
            createdAt: DateTime.now()),
      ];

      final fixtures = engine.generateRoundRobinFixtures(
        tournamentId: 'tourn_1',
        teams: teams,
        startDate: DateTime.now(),
      );

      // 3 teams round robin = 3*(3-1)/2 = 3 matches
      expect(fixtures.length, equals(3));
      expect(fixtures.any((f) => f.teamA == 'Team A' && f.teamB == 'Team B'),
          isTrue);
      expect(fixtures.any((f) => f.teamA == 'Team A' && f.teamB == 'Team C'),
          isTrue);
      expect(fixtures.any((f) => f.teamA == 'Team B' && f.teamB == 'Team C'),
          isTrue);
    });
  });
}
