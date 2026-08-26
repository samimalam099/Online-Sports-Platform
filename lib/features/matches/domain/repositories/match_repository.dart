import '../entities/match_filter.dart';
import '../entities/sports_match.dart';

abstract class MatchRepository {
  Future<List<SportsMatch>> getMatches({
    MatchFilter? filter,
    double? userLat,
    double? userLng,
  });

  Future<SportsMatch?> getMatchById(String id);
  Future<List<SportsMatch>> getMatchesByTournament(String tournamentId);
  Future<bool> followMatch({required String userId, required String matchId});
  Future<bool> unfollowMatch({required String userId, required String matchId});
  Future<bool> isMatchFollowed(
      {required String userId, required String matchId});
  Future<List<String>> getFollowedMatchIds({required String userId});
}
