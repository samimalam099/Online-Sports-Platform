import '../../../../core/utils/distance_calculator.dart';
import '../../domain/entities/match_enums.dart';
import '../../domain/entities/match_filter.dart';
import '../../domain/entities/sports_match.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_local_data_source.dart';

class MatchRepositoryImpl implements MatchRepository {
  final MatchLocalDataSource _dataSource;

  MatchRepositoryImpl(this._dataSource);

  @override
  Future<List<SportsMatch>> getMatches({
    MatchFilter? filter,
    double? userLat,
    double? userLng,
  }) async {
    List<SportsMatch> list = List<SportsMatch>.from(_dataSource.getMatches());

    if (filter != null) {
      // 1. Search Query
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
        final maxKm = filter.maxDistanceKm ?? 50.0;
        list = list.where((m) {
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
    return _dataSource.getMatchById(id);
  }

  @override
  Future<List<SportsMatch>> getMatchesByTournament(String tournamentId) async {
    return _dataSource.getMatchesByTournament(tournamentId);
  }

  @override
  Future<bool> followMatch({
    required String userId,
    required String matchId,
  }) async {
    return _dataSource.followMatch(userId, matchId);
  }

  @override
  Future<bool> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    return _dataSource.unfollowMatch(userId, matchId);
  }

  @override
  Future<bool> isMatchFollowed({
    required String userId,
    required String matchId,
  }) async {
    return _dataSource.isMatchFollowed(userId, matchId);
  }

  @override
  Future<List<String>> getFollowedMatchIds({required String userId}) async {
    return _dataSource.getFollowedMatchIds(userId);
  }
}
