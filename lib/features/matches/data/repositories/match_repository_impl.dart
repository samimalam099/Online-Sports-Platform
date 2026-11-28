import '../../../../core/utils/distance_calculator.dart';
import '../../domain/entities/match_enums.dart';
import '../../domain/entities/match_filter.dart';
import '../../domain/entities/sports_match.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_local_data_source.dart';

import '../datasources/match_remote_data_source.dart';

class MatchRepositoryImpl implements MatchRepository {
  final MatchRemoteDataSource? _remoteDataSource;
  final MatchLocalDataSource? _localDataSource;

  MatchRepositoryImpl([dynamic dataSource])
      : _remoteDataSource =
            dataSource is MatchRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is MatchLocalDataSource
            ? dataSource
            : (dataSource == null ? MatchLocalDataSource() : null);

  MatchRepositoryImpl.remote(MatchRemoteDataSource remoteDataSource)
      : _remoteDataSource = remoteDataSource,
        _localDataSource = null;

  @override
  Future<List<SportsMatch>> getMatches({
    MatchFilter? filter,
    double? userLat,
    double? userLng,
  }) async {
    List<SportsMatch> list = [];
    if (_remoteDataSource != null) {
      try {
        list = await _remoteDataSource.getMatches(
          sportId: filter?.sportId,
          search: filter?.searchQuery,
        );
      } catch (_) {
        list = [];
      }
    }

    if (filter != null) {
      // 1. Search Query (also filters locally if remote returned broader results)
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        final query = filter.searchQuery!.trim().toLowerCase();
        list = list.where((m) {
          return m.teamAName.toLowerCase().contains(query) ||
              m.teamBName.toLowerCase().contains(query) ||
              (m.tournamentName?.toLowerCase().contains(query) ?? false) ||
              m.sportName.toLowerCase().contains(query) ||
              m.venueName.toLowerCase().contains(query);
        }).toList();
      }

      // 2. Sport Filter
      if (filter.sportId != null && filter.sportId!.isNotEmpty) {
        list = list.where((m) => m.sportId == filter.sportId).toList();
      }

      // 3. Match Type Filter
      if (filter.matchType != null) {
        list = list.where((m) => m.matchType == filter.matchType).toList();
      }

      // 4. Status Filter
      if (filter.status != null) {
        list = list.where((m) => m.status == filter.status).toList();
      }

      // 5. Tournament Filter
      if (filter.tournamentId != null) {
        list =
            list.where((m) => m.tournamentId == filter.tournamentId).toList();
      }

      // 6. Distance Radius / Scope Filter
      if (filter.scope == MatchFilterScope.nearby &&
          userLat != null &&
          userLng != null) {
        final maxKm = filter.maxDistanceKm ?? 100.0;
        list = list.where((m) {
          if (m.latitude == 0.0 || m.longitude == 0.0) return true;
          final dist = DistanceCalculator.calculateDistanceInKm(
            userLat,
            userLng,
            m.latitude,
            m.longitude,
          );
          return dist <= maxKm;
        }).toList();
      }
    }

    return list;
  }

  @override
  Future<SportsMatch?> getMatchById(String id) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getMatchById(id);
    }
    return null;
  }

  @override
  Future<List<SportsMatch>> getMatchesByTournament(String tournamentId) async {
    if (_remoteDataSource != null) {
      final matches = await _remoteDataSource.getMatches();
      return matches.where((m) => m.tournamentId == tournamentId).toList();
    }
    return [];
  }

  @override
  Future<bool> followMatch({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.followMatch(userId, matchId);
    }
    return _localDataSource?.followMatch(userId, matchId) ?? false;
  }

  @override
  Future<bool> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.unfollowMatch(userId, matchId);
    }
    return _localDataSource?.unfollowMatch(userId, matchId) ?? false;
  }

  @override
  Future<bool> isMatchFollowed({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.isMatchFollowed(userId, matchId);
    }
    return _localDataSource?.isMatchFollowed(userId, matchId) ?? false;
  }

  @override
  Future<List<String>> getFollowedMatchIds({required String userId}) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getFollowedMatchIds(userId);
    }
    return _localDataSource?.getFollowedMatchIds(userId) ?? [];
  }
}
