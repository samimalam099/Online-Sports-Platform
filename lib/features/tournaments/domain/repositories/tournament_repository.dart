import '../../../matches/domain/entities/sports_match.dart';
import '../entities/match_official_assignment.dart';
import '../entities/match_score.dart';
import '../entities/points_table.dart';
import '../entities/reschedule_request.dart';
import '../entities/sports_team.dart';
import '../entities/tournament.dart';
import '../entities/tournament_announcement.dart';
import '../entities/tournament_enums.dart';
import '../entities/tournament_filter.dart';
import '../entities/tournament_registration.dart';
import '../entities/tournament_standing.dart';
import '../entities/tournament_stats_and_leaderboard.dart';

abstract class TournamentRepository {
  Future<List<Tournament>> getTournaments({
    TournamentFilter? filter,
    TournamentLevel? level,
    ParticipantType? participantType,
    TournamentSortOption sortOption = TournamentSortOption.recommended,
    double? userLat,
    double? userLng,
    String? organizerId,
  });

  Future<Tournament?> getTournamentById(String id);
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId);
  Future<List<TournamentStanding>> getTournamentStandings(String tournamentId);
  Future<PointsTable> getPointsTable(String tournamentId);
  Future<List<SportsTeam>> getTournamentTeams(String tournamentId);
  Future<SportsTeam?> getTeamById(String teamId);
  Future<List<TournamentAnnouncement>> getTournamentAnnouncements(
      String tournamentId);

  Future<TournamentRegistration> registerTournament({
    required String tournamentId,
    required String userId,
    String? teamId,
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  });

  Future<Tournament> createTournament(Tournament tournament);
  Future<String> uploadTournamentImage(String filePath);
  Future<MatchScore> updateMatchLiveScore({
    required String matchId,
    required String sportId,
    required String homeScoreText,
    required String awayScoreText,
    String statusText = 'Match Live',
    int homePoints = 0,
    int awayPoints = 0,
  });

  Future<MatchOfficialAssignment> assignMatchOfficial(
      MatchOfficialAssignment assignment);
  Future<List<MatchOfficialAssignment>> getMatchOfficialsForMatch(
      String matchId);

  Future<TournamentLeaderboard> getLeaderboard(String tournamentId);
  Future<List<TournamentPlayerStat>> getPlayerStats(String tournamentId);
  Future<List<RescheduleRequest>> getRescheduleRequests(String tournamentId);
  Future<RescheduleRequest> submitRescheduleRequest(RescheduleRequest request);
  Future<bool> approveRescheduleRequest(String requestId);

  Future<List<TournamentRegistration>> getMyRegistrations(
      {required String userId});
  Future<bool> followTournament(
      {required String userId, required String tournamentId});
  Future<bool> unfollowTournament(
      {required String userId, required String tournamentId});
  Future<bool> isTournamentFollowed(
      {required String userId, required String tournamentId});
  Future<List<String>> getFollowedTournamentIds({required String userId});
}
