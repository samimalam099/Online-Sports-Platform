import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/tournaments/presentation/pages/create_tournament_page.dart';
import '../../../features/tournaments/presentation/pages/live_match_scoring_page.dart';
import '../../../features/tournaments/presentation/pages/my_tournaments_page.dart';
import '../../../features/tournaments/presentation/pages/official_assignment_page.dart';
import '../../../features/tournaments/presentation/pages/organizer_tournament_dashboard_page.dart';
import '../../../features/tournaments/presentation/pages/player_statistics_page.dart';
import '../../../features/tournaments/presentation/pages/player_tournament_dashboard_page.dart';
import '../../../features/tournaments/presentation/pages/reschedule_approval_page.dart';
import '../../../features/tournaments/presentation/pages/team_detail_page.dart';
import '../../../features/tournaments/presentation/pages/team_registration_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_detail_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_fixtures_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_leaderboard_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_registration_confirmation_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_registration_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_registration_summary_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_standings_page.dart';
import '../../../features/tournaments/presentation/pages/tournament_teams_page.dart';
import '../../../features/tournaments/presentation/pages/tournaments_page.dart';
import '../../../features/matches/presentation/pages/match_detail_page.dart';

final List<RouteBase> tournamentRoutes = [
  GoRoute(
    path: AppRoutes.createTournamentDetail,
    builder: (context, state) => const CreateTournamentPage(),
  ),
  GoRoute(
    path: AppRoutes.liveScoring,
    builder: (context, state) {
      var id = state.pathParameters['id'];
      if (id == null || id == ':id' || id.isEmpty) {
        id = 'da81ae1b-9850-482e-9f31-c4052d2a6079';
      }
      return LiveMatchScoringPage(matchId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.officialAssignment,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'match_101';
      return OfficialAssignmentPage(matchId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentLeaderboard,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'tourn_1';
      return TournamentLeaderboardPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.playerStats,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'tourn_1';
      return PlayerStatisticsPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.rescheduleApproval,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'tourn_1';
      return RescheduleApprovalPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.myTournaments,
    builder: (context, state) => const MyTournamentsPage(),
  ),
  GoRoute(
    path: AppRoutes.teamRegistration,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'tourn_1';
      return TeamRegistrationPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournaments,
    builder: (context, state) => const TournamentsPage(),
  ),
  GoRoute(
    path: AppRoutes.matchDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return MatchDetailPage(matchId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TournamentDetailPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentFixtures,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TournamentFixturesPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentStandings,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TournamentStandingsPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentTeams,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TournamentTeamsPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentRegister,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TournamentRegistrationPage(tournamentId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentRegisterSummary,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      final teamId = state.uri.queryParameters['teamId'];
      final type = state.uri.queryParameters['type'];
      return TournamentRegistrationSummaryPage(
        tournamentId: id,
        teamId: teamId,
        type: type,
      );
    },
  ),
  GoRoute(
    path: AppRoutes.tournamentRegisterConfirmation,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      final regId = state.uri.queryParameters['regId'] ?? 'REG-000';
      return TournamentRegistrationConfirmationPage(
        tournamentId: id,
        regId: regId,
      );
    },
  ),
  GoRoute(
    path: AppRoutes.teamDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      return TeamDetailPage(teamId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.playerTournamentDashboard,
    builder: (context, state) => const PlayerTournamentDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerTournamentDashboard,
    builder: (context, state) => const OrganizerTournamentDashboardPage(),
  ),
];
