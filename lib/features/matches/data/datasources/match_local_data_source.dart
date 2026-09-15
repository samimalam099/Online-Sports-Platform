import '../../domain/entities/match_enums.dart';
import '../../domain/entities/match_event.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/sports_match.dart';

class MatchLocalDataSource {
  final List<SportsMatch> _matches = [];
  final Set<String> _followedMatchIds = {};

  MatchLocalDataSource() {
    _initDemoMatches();
  }

  void _initDemoMatches() {
    // Empty clean production state
  }

  List<SportsMatch> getMatches() => List.unmodifiable(_matches);

  SportsMatch? getMatchById(String id) {
    try {
      return _matches.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  List<SportsMatch> getMatchesByTournament(String tournamentId) {
    return _matches.where((m) => m.tournamentId == tournamentId).toList();
  }

  bool followMatch(String userId, String matchId) {
    _followedMatchIds.add(matchId);
    return true;
  }

  bool unfollowMatch(String userId, String matchId) {
    _followedMatchIds.remove(matchId);
    return true;
  }

  bool isMatchFollowed(String userId, String matchId) {
    return _followedMatchIds.contains(matchId);
  }

  List<String> getFollowedMatchIds(String userId) {
    return _followedMatchIds.toList();
  }
}
