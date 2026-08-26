import '../entities/tournament_fixture.dart';
import '../entities/tournament_team.dart';

class TournamentFormatEngine {
  List<TournamentFixture> generateRoundRobinFixtures({
    required String tournamentId,
    required List<TournamentTeam> teams,
    required DateTime startDate,
  }) {
    final List<TournamentFixture> fixtures = [];
    if (teams.length < 2) return fixtures;

    int matchCounter = 1;
    DateTime matchDate = startDate;

    for (int i = 0; i < teams.length; i++) {
      for (int j = i + 1; j < teams.length; j++) {
        fixtures.add(
          TournamentFixture(
            id: 'fix_rr_$matchCounter',
            tournamentId: tournamentId,
            round: 1,
            matchId: 'match_rr_$matchCounter',
            teamA: teams[i].name,
            teamB: teams[j].name,
            scheduledAt: matchDate,
          ),
        );
        matchCounter++;
        matchDate = matchDate.add(const Duration(hours: 2));
      }
    }
    return fixtures;
  }

  List<TournamentFixture> generateKnockoutFixtures({
    required String tournamentId,
    required List<TournamentTeam> teams,
    required DateTime startDate,
  }) {
    final List<TournamentFixture> fixtures = [];
    if (teams.length < 2) return fixtures;

    int matchCounter = 1;
    DateTime matchDate = startDate;

    for (int i = 0; i < teams.length - 1; i += 2) {
      fixtures.add(
        TournamentFixture(
          id: 'fix_ko_$matchCounter',
          tournamentId: tournamentId,
          round: 1,
          matchId: 'match_ko_$matchCounter',
          teamA: teams[i].name,
          teamB: teams[i + 1].name,
          scheduledAt: matchDate,
        ),
      );
      matchCounter++;
      matchDate = matchDate.add(const Duration(hours: 3));
    }
    return fixtures;
  }
}
