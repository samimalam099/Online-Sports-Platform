import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/domain/entities/competition.dart';
import 'package:sports_platform/features/tournaments/domain/entities/sport_competition_config.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament_profile.dart';

void main() {
  group('Competition Architecture & Sport Config Tests', () {
    test('Competition verifies registration window open state', () {
      final comp = Competition(
        id: 'comp_101',
        name: 'Jaipur Premier League',
        sportId: 'cricket',
        type: CompetitionType.league,
        status: CompetitionStatus.registrationOpen,
        organizerId: 'org_1',
        location: 'Jaipur, Rajasthan',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        registrationOpenDate: DateTime.now().subtract(const Duration(days: 2)),
        registrationCloseDate: DateTime.now().add(const Duration(days: 5)),
      );

      expect(comp.isRegistrationOpen, isTrue);
    });

    test('SportCompetitionConfig defines sport rules without hardcoding', () {
      const config = SportCompetitionConfig(
        sportId: 'cricket',
        scoringType: 'runs_wickets',
        matchDurationMinutes: 180,
        teamSize: 11,
        minPlayersPerTeam: 11,
        maxPlayersPerTeam: 16,
        pointsForWin: 2,
        pointsForDraw: 1,
        pointsForLoss: 0,
      );

      expect(config.pointsForWin, equals(2));
      expect(config.scoringType, equals('runs_wickets'));
    });

    test('TournamentProfile handles verified organizer status and entry types',
        () {
      const profile = TournamentProfile(
        competitionId: 'comp_101',
        description: 'Open Cricket Championship',
        logo: '',
        coverImage: '',
        rules: 'Standard T20 Rules',
        category: 'Open',
        skillLevel: 'Advanced',
        maxParticipants: 16,
        entryType: EntryType.team,
        registrationFee: 1500.0,
        verificationStatus: 'verified',
      );

      expect(profile.isVerified, isTrue);
      expect(profile.entryType, equals(EntryType.team));
    });
  });
}
