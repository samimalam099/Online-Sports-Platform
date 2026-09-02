import '../../../../core/utils/distance_calculator.dart';
import '../../../matches/data/datasources/match_local_data_source.dart';
import '../../../matches/domain/entities/sports_match.dart';
import '../../domain/entities/match_official_assignment.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/points_table.dart';
import '../../domain/entities/reschedule_request.dart';
import '../../domain/entities/sports_team.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_announcement.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_filter.dart';
import '../../domain/entities/tournament_registration.dart';
import '../../domain/entities/tournament_standing.dart';
import '../../domain/entities/tournament_stats_and_leaderboard.dart';
import '../../domain/repositories/tournament_repository.dart';
import '../datasources/tournament_local_data_source.dart';

class TournamentRepositoryImpl implements TournamentRepository {
  final TournamentLocalDataSource _dataSource;
  final MatchLocalDataSource _matchDataSource;

  TournamentRepositoryImpl(this._dataSource, this._matchDataSource);

  @override
  Future<List<Tournament>> getTournaments({
    TournamentFilter? filter,
    TournamentLevel? level,
    ParticipantType? participantType,
    TournamentSortOption sortOption = TournamentSortOption.recommended,
    double? userLat,
    double? userLng,
  }) async {
    List<Tournament> list = List<Tournament>.from(_dataSource.getTournaments(
        level: level, participantType: participantType));

    if (filter != null) {
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        final query = filter.searchQuery!.trim().toLowerCase();
        list = list.where((t) {
          return t.name.toLowerCase().contains(query) ||
              t.sportName.toLowerCase().contains(query) ||
              t.city.toLowerCase().contains(query) ||
              t.organizer.name.toLowerCase().contains(query);
        }).toList();
      }

      if (filter.sportId != null && filter.sportId!.isNotEmpty) {
        list = list.where((t) => t.sportId == filter.sportId).toList();
      }

      if (filter.status != null) {
        list = list.where((t) => t.status == filter.status).toList();
      }

      if (filter.registrationType != null) {
        list = list
            .where((t) => t.allowedRegistrationType == filter.registrationType)
            .toList();
      }

      if (filter.onlyVerifiedOrganizer) {
        list = list.where((t) => t.organizer.isVerified).toList();
      }
    }

    switch (sortOption) {
      case TournamentSortOption.recommended:
        break;
      case TournamentSortOption.nearest:
        if (userLat != null && userLng != null) {
          list.sort((a, b) {
            final dA = DistanceCalculator.calculateDistanceInKm(
                userLat, userLng, a.latitude, a.longitude);
            final dB = DistanceCalculator.calculateDistanceInKm(
                userLat, userLng, b.latitude, b.longitude);
            return dA.compareTo(dB);
          });
        }
        break;
      case TournamentSortOption.startingSoon:
        list.sort((a, b) => a.startDate.compareTo(b.startDate));
        break;
      case TournamentSortOption.mostPopular:
        list.sort((a, b) =>
            b.currentRegisteredTeams.compareTo(a.currentRegisteredTeams));
        break;
      case TournamentSortOption.registrationClosingSoon:
        list.sort((a, b) => a.registrationEnd.compareTo(b.registrationEnd));
        break;
    }

    return list;
  }

  @override
  Future<Tournament?> getTournamentById(String id) async {
    return _dataSource.getTournamentById(id);
  }

  @override
  Future<Tournament> createTournament(Tournament tournament) async {
    return _dataSource.createTournament(tournament);
  }

  @override
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId) async {
    return _matchDataSource.getMatchesByTournament(tournamentId);
  }

  @override
  Future<List<TournamentStanding>> getTournamentStandings(
      String tournamentId) async {
    return _dataSource.getTournamentStandings(tournamentId);
  }

  @override
  Future<PointsTable> getPointsTable(String tournamentId) async {
    return _dataSource.getPointsTable(tournamentId);
  }

  @override
  Future<TournamentLeaderboard> getLeaderboard(String tournamentId) async {
    return _dataSource.getLeaderboard(tournamentId);
  }

  @override
  Future<List<TournamentPlayerStat>> getPlayerStats(String tournamentId) async {
    return _dataSource.getPlayerStats(tournamentId);
  }

  @override
  Future<List<RescheduleRequest>> getRescheduleRequests(
      String tournamentId) async {
    return _dataSource.getRescheduleRequests(tournamentId);
  }

  @override
  Future<RescheduleRequest> submitRescheduleRequest(
      RescheduleRequest request) async {
    return _dataSource.submitRescheduleRequest(request);
  }

  @override
  Future<bool> approveRescheduleRequest(String requestId) async {
    return _dataSource.approveRescheduleRequest(requestId);
  }

  @override
  Future<MatchScore> updateMatchLiveScore({
    required String matchId,
    required String sportId,
    required String homeScoreText,
    required String awayScoreText,
    String statusText = 'Match Live',
    int homePoints = 0,
    int awayPoints = 0,
  }) async {
    return _dataSource.updateMatchLiveScore(
      matchId: matchId,
      sportId: sportId,
      homeScoreText: homeScoreText,
      awayScoreText: awayScoreText,
      statusText: statusText,
      homePoints: homePoints,
      awayPoints: awayPoints,
    );
  }

  @override
  Future<MatchOfficialAssignment> assignMatchOfficial(
      MatchOfficialAssignment assignment) async {
    return _dataSource.assignMatchOfficial(assignment);
  }

  @override
  Future<List<MatchOfficialAssignment>> getMatchOfficialsForMatch(
      String matchId) async {
    return _dataSource.getMatchOfficialsForMatch(matchId);
  }

  @override
  Future<List<SportsTeam>> getTournamentTeams(String tournamentId) async {
    return _dataSource.getTournamentTeams(tournamentId);
  }

  @override
  Future<SportsTeam?> getTeamById(String teamId) async {
    return _dataSource.getTeamById(teamId);
  }

  @override
  Future<List<TournamentAnnouncement>> getTournamentAnnouncements(
      String tournamentId) async {
    return _dataSource.getTournamentAnnouncements(tournamentId);
  }

  @override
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
  }) async {
    return _dataSource.registerTournament(
      tournamentId: tournamentId,
      userId: userId,
      teamId: teamId,
      registrationType: registrationType,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
    );
  }

  @override
  Future<List<TournamentRegistration>> getMyRegistrations(
      {required String userId}) async {
    return _dataSource.getMyRegistrations(userId);
  }

  @override
  Future<bool> followTournament({
    required String userId,
    required String tournamentId,
  }) async {
    return _dataSource.followTournament(userId, tournamentId);
  }

  @override
  Future<bool> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    return _dataSource.unfollowTournament(userId, tournamentId);
  }

  @override
  Future<bool> isTournamentFollowed({
    required String userId,
    required String tournamentId,
  }) async {
    return _dataSource.isTournamentFollowed(userId, tournamentId);
  }

  @override
  Future<List<String>> getFollowedTournamentIds({
    required String userId,
  }) async {
    return _dataSource.getFollowedTournamentIds(userId);
  }
}
