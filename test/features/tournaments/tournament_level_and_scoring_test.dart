import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/matches/data/datasources/match_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/repositories/tournament_repository_impl.dart';
import 'package:sports_platform/features/tournaments/domain/entities/fixture_generator.dart';
import 'package:sports_platform/features/tournaments/domain/entities/match_official_assignment.dart';
import 'package:sports_platform/features/tournaments/domain/entities/match_score.dart';
import 'package:sports_platform/features/tournaments/domain/entities/reschedule_request.dart';
import 'package:sports_platform/features/tournaments/domain/entities/scoring_engine.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament_enums.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament_organizer.dart';

void main() {
  group('Phase 26: Tournament Level, Scoring & Management Tests', () {
    late TournamentLocalDataSource dataSource;
    late MatchLocalDataSource matchDataSource;
    late TournamentRepositoryImpl repository;

    setUp(() {
      dataSource = TournamentLocalDataSource();
      matchDataSource = MatchLocalDataSource();
      repository = TournamentRepositoryImpl(dataSource, matchDataSource);
    });

    test(
        'getTournaments filters by TournamentLevel (Local, Academy, State, National)',
        () async {
      final localTournaments =
          await repository.getTournaments(level: TournamentLevel.local);
      expect(localTournaments.every((t) => t.level == TournamentLevel.local),
          isTrue);

      final stateTournaments =
          await repository.getTournaments(level: TournamentLevel.state);
      expect(stateTournaments.every((t) => t.level == TournamentLevel.state),
          isTrue);

      final nationalTournaments =
          await repository.getTournaments(level: TournamentLevel.national);
      expect(
          nationalTournaments.every((t) => t.level == TournamentLevel.national),
          isTrue);
    });

    test('FixtureGenerator generates Group + Knockout fixtures correctly', () {
      final fixtures = FixtureGenerator.generateGroupAndKnockout(
        competitionId: 'comp_101',
        participantIds: ['p1', 'p2', 'p3'],
        participantNames: ['Team A', 'Team B', 'Team C'],
        venueId: 'v1',
        venueName: 'SMS Stadium',
        startDate: DateTime.now(),
      );

      expect(fixtures.length, equals(4)); // 3 group matches + 1 final
      expect(fixtures.last.round, equals('Final'));
    });

    test('ScoringEngine returns appropriate sport adapter and records scores',
        () {
      final adapter = ScoringEngine.getAdapter('cricket');
      expect(adapter, isA<CricketScoringAdapter>());

      const initialScore = MatchScore(
        matchId: 'm1',
        sportId: 'cricket',
        homeScoreText: '185/4 (20.0)',
        awayScoreText: '142/8 (19.0)',
        lastUpdated: null,
      );

      final updated = adapter.recordScore(
        currentScore: initialScore,
        eventType: 'run',
        eventMetadata: {'runs': 4, 'isWicket': false},
      );

      expect(updated.awayScoreText, contains('146/8'));
    });

    test('getLeaderboard and getPlayerStats return top performers', () async {
      final leaderboard = await repository.getLeaderboard('tourn_1');
      expect(leaderboard.topPlayers.isNotEmpty, isTrue);
      expect(leaderboard.topPlayers.first.playerName, equals('Rahul Sharma'));

      final stats = await repository.getPlayerStats('tourn_1');
      expect(stats.length, equals(leaderboard.topPlayers.length));
    });

    test('submitRescheduleRequest and approveRescheduleRequest update status',
        () async {
      final req = await repository.submitRescheduleRequest(
        const RescheduleRequest(
          id: 'rr_test_1',
          matchId: 'match_999',
          oldTime: '2026-08-28 09:00 AM',
          newTime: '2026-08-28 04:00 PM',
          reason: 'Venue floodlight maintenance',
          requestedBy: 'Organizer Admin',
        ),
      );

      expect(req.status, equals('pending'));

      final isApproved = await repository.approveRescheduleRequest('rr_test_1');
      expect(isApproved, isTrue);

      final requests = await repository.getRescheduleRequests('tourn_1');
      expect(requests.any((r) => r.id == 'rr_test_1' && r.status == 'approved'),
          isTrue);
    });

    test('createTournament inserts new tournament into repository', () async {
      final created = await repository.createTournament(
        Tournament(
          id: 'tourn_test_1',
          organizerId: 'org_test',
          name: 'Jaipur Grassroots Football Cup',
          description: 'Grassroots tournament',
          sportId: 'football',
          sportName: 'Football',
          level: TournamentLevel.local,
          format: CompetitionFormat.knockout,
          participantType: ParticipantType.team,
          location: 'Jaipur Sports Complex',
          city: 'Jaipur',
          state: 'Rajasthan',
          country: 'India',
          latitude: 26.9,
          longitude: 75.8,
          venueId: 'v1',
          venueName: 'Jaipur Ground',
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          registrationStart: '2026-08-01',
          registrationEnd: '2026-08-30',
          maxParticipants: 8,
          currentRegisteredTeams: 4,
          entryFee: 1000,
          entryFeeInPaise: 100000,
          currency: 'INR',
          status: TournamentStatus.registrationOpen,
          verificationStatus: TournamentVerificationStatus.verified,
          coverImage: 'https://img.test',
          prizePoolText: '₹20,000',
          rulesSummary: '7-a-side rules',
          organizer: const TournamentOrganizer(
            id: 'org_test',
            name: 'Local Association',
            logo: '🏆',
            description: 'Test org',
            isVerified: true,
            rating: 4.5,
            tournamentsOrganized: 3,
          ),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      expect(created.id, equals('tourn_test_1'));
      final fetch = await repository.getTournamentById('tourn_test_1');
      expect(fetch, isNotNull);
      expect(fetch!.name, equals('Jaipur Grassroots Football Cup'));
      expect(fetch.isVerified, isTrue);
    });

    test('updateMatchLiveScore updates score text and status', () async {
      final updatedScore = await repository.updateMatchLiveScore(
        matchId: 'match_101',
        sportId: 'cricket',
        homeScoreText: '190/5 (20.0)',
        awayScoreText: '188/9 (20.0)',
        statusText: 'Final: Home Team won by 2 runs',
        homePoints: 2,
        awayPoints: 0,
      );

      expect(updatedScore.homeScoreText, equals('190/5 (20.0)'));
      expect(updatedScore.isCompleted, isTrue);
    });

    test('assignMatchOfficial stores official assignment for match', () async {
      final assignment = await repository.assignMatchOfficial(
        MatchOfficialAssignment(
          id: 'moa_test_1',
          matchId: 'match_101',
          officialId: 'off_99',
          officialName: 'Rahul Dravid',
          officialAvatar: 'https://i.pravatar.cc/150',
          role: OfficialRole.referee,
          certificationNumber: 'CERT-8877',
          isConfirmed: true,
          assignedAt: DateTime.now(),
        ),
      );

      expect(assignment.officialName, equals('Rahul Dravid'));
      final officials = await repository.getMatchOfficialsForMatch('match_101');
      expect(officials.any((o) => o.officialName == 'Rahul Dravid'), isTrue);
    });

    test('getPointsTable returns ranked entries with Net Run Rate', () async {
      final table = await repository.getPointsTable('tourn_1');
      expect(table.entries.isNotEmpty, isTrue);
      expect(table.entries.first.rank, equals(1));
      expect(table.entries.first.netRunRate, greaterThan(0));
    });
  });
}
