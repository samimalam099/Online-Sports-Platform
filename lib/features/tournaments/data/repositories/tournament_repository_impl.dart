import '../../../../core/utils/distance_calculator.dart';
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

import '../datasources/tournament_remote_data_source.dart';

class TournamentRepositoryImpl implements TournamentRepository {
  final TournamentRemoteDataSource? _remoteDataSource;
  final TournamentLocalDataSource? _localDataSource;

  TournamentRepositoryImpl([dynamic dataSource, dynamic matchDataSource])
      : _remoteDataSource =
            dataSource is TournamentRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is TournamentLocalDataSource
            ? dataSource
            : (dataSource == null ? TournamentLocalDataSource() : null);

  TournamentRepositoryImpl.remote(TournamentRemoteDataSource remoteDataSource)
      : _remoteDataSource = remoteDataSource,
        _localDataSource = TournamentLocalDataSource();

  @override
  Future<List<Tournament>> getTournaments({
    TournamentFilter? filter,
    TournamentLevel? level,
    ParticipantType? participantType,
    TournamentSortOption sortOption = TournamentSortOption.recommended,
    double? userLat,
    double? userLng,
    String? organizerId,
  }) async {
    List<Tournament> list;
    if (_remoteDataSource != null) {
      List<Tournament> remoteList = [];
      try {
        remoteList = await _remoteDataSource.getTournaments(
          sportId: filter?.sportId,
          city: filter?.city,
          status: filter?.status?.toBackendString(),
          search: filter?.searchQuery,
          organizerId: organizerId,
        );
      } catch (_) {
        remoteList = [];
      }

      list = remoteList;
      if (organizerId != null && organizerId.isNotEmpty) {
        list = list.where((t) => t.organizerId == organizerId || t.organizer.id == organizerId).toList();
      }
      if (level != null) {
        list = list.where((t) => t.level == level).toList();
      }
      if (participantType != null) {
        list = list.where((t) => t.participantType == participantType).toList();
      }
    } else {
      list = _localDataSource?.getTournaments(
            level: level,
            participantType: participantType,
          ) ??
          [];
    }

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
    if (_remoteDataSource != null) {
      return _remoteDataSource.getTournamentById(id);
    }
    return _localDataSource?.getTournamentById(id);
  }

  @override
  Future<Tournament> createTournament(Tournament tournament) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.createTournament(tournament);
    }
    return _localDataSource?.createTournament(tournament) ?? tournament;
  }

  @override
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getTournamentFixtures(tournamentId);
    }
    return [];
  }

  @override
  Future<List<TournamentStanding>> getTournamentStandings(
      String tournamentId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getTournamentStandings(tournamentId);
    }
    return _localDataSource?.getTournamentStandings(tournamentId) ?? [];
  }

  @override
  Future<PointsTable> getPointsTable(String tournamentId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getPointsTable(tournamentId);
    }
    return _localDataSource?.getPointsTable(tournamentId) ??
        PointsTable(
          tournamentId: tournamentId,
          groupName: 'Overall',
          entries: const [],
        );
  }

  @override
  Future<TournamentLeaderboard> getLeaderboard(String tournamentId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getLeaderboard(tournamentId);
    }
    return _localDataSource?.getLeaderboard(tournamentId) ??
        TournamentLeaderboard(
          tournamentId: tournamentId,
          topPlayers: const [],
          topTeams: const [],
        );
  }

  @override
  Future<List<TournamentPlayerStat>> getPlayerStats(String tournamentId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getPlayerStats(tournamentId);
    }
    return [];
  }

  @override
  Future<List<RescheduleRequest>> getRescheduleRequests(
      String tournamentId) async {
    return _localDataSource?.getRescheduleRequests(tournamentId) ?? [];
  }

  @override
  Future<RescheduleRequest> submitRescheduleRequest(
      RescheduleRequest request) async {
    return _localDataSource?.submitRescheduleRequest(request) ?? request;
  }

  @override
  Future<bool> approveRescheduleRequest(String requestId) async {
    return _localDataSource?.approveRescheduleRequest(requestId) ?? true;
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
    if (_localDataSource != null) {
      return _localDataSource.updateMatchLiveScore(
        matchId: matchId,
        sportId: sportId,
        homeScoreText: homeScoreText,
        awayScoreText: awayScoreText,
        statusText: statusText,
        homePoints: homePoints,
        awayPoints: awayPoints,
      );
    }
    return MatchScore(
      matchId: matchId,
      sportId: sportId,
      homeScoreText: homeScoreText,
      awayScoreText: awayScoreText,
      currentStatusText: statusText,
      homePoints: homePoints,
      awayPoints: awayPoints,
    );
  }

  @override
  Future<MatchOfficialAssignment> assignMatchOfficial(
      MatchOfficialAssignment assignment) async {
    if (_localDataSource != null) {
      return _localDataSource.assignMatchOfficial(assignment);
    }
    return assignment;
  }

  @override
  Future<List<MatchOfficialAssignment>> getMatchOfficialsForMatch(
      String matchId) async {
    return _localDataSource?.getMatchOfficialsForMatch(matchId) ?? [];
  }

  @override
  Future<List<SportsTeam>> getTournamentTeams(String tournamentId) async {
    return _localDataSource?.getTournamentTeams(tournamentId) ?? [];
  }

  @override
  Future<SportsTeam?> getTeamById(String teamId) async {
    return _localDataSource?.getTeamById(teamId);
  }

  @override
  Future<List<TournamentAnnouncement>> getTournamentAnnouncements(
      String tournamentId) async {
    return _localDataSource?.getTournamentAnnouncements(tournamentId) ?? [];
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
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.registerTournament(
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
      } catch (_) {}
    }
    return _localDataSource!.registerTournament(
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
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.getMyRegistrations(userId: userId);
      } catch (_) {}
    }
    return _localDataSource?.getMyRegistrations(userId) ?? [];
  }

  @override
  Future<bool> followTournament({
    required String userId,
    required String tournamentId,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return remote.followTournament(userId, tournamentId);
      } catch (_) {}
    }
    return _localDataSource?.followTournament(userId, tournamentId) ?? false;
  }

  @override
  Future<bool> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return remote.unfollowTournament(userId, tournamentId);
      } catch (_) {}
    }
    return _localDataSource?.unfollowTournament(userId, tournamentId) ?? false;
  }

  @override
  Future<bool> isTournamentFollowed({
    required String userId,
    required String tournamentId,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return remote.isTournamentFollowed(userId, tournamentId);
      } catch (_) {}
    }
    return _localDataSource?.isTournamentFollowed(userId, tournamentId) ?? false;
  }

  @override
  Future<List<String>> getFollowedTournamentIds({
    required String userId,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return remote.getFollowedTournamentIds(userId);
      } catch (_) {}
    }
    return _localDataSource?.getFollowedTournamentIds(userId) ?? [];
  }

  @override
  Future<String> uploadTournamentImage(String filePath) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      return remote.uploadTournamentImage(filePath);
    }
    return '';
  }

}
