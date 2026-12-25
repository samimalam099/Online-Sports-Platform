import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/match_enums.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/sports_match.dart';

abstract class MatchRemoteDataSource {
  Future<List<SportsMatch>> getMatches({
    String? sportId,
    String? city,
    String? status,
    String? matchType,
    String? search,
  });
  Future<SportsMatch?> getMatchById(String id);
  Future<void> registerPlayer(String matchId);
  Future<void> cancelRegistration(String matchId);
  bool followMatch(String userId, String matchId);
  bool unfollowMatch(String userId, String matchId);
  bool isMatchFollowed(String userId, String matchId);
  List<String> getFollowedMatchIds(String userId);
}

class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  final ApiClient _apiClient;
  final Set<String> _followed = {};

  MatchRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  SportsMatch _mapJsonToMatch(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final title = (json['title'] ?? 'Sports Match').toString();
    final sport = json['sport'] is Map ? json['sport'] as Map : {};
    final tourn = json['tournament'] is Map ? json['tournament'] as Map : null;
    final tournSport = tourn?['sport'] is Map ? (tourn!['sport'] as Map) : null;
    final rawSportName = (sport['name'] ?? tournSport?['name'] ?? '').toString().trim();
    final sportName = rawSportName.isNotEmpty && rawSportName.toLowerCase() != 'null'
        ? rawSportName
        : 'Cricket';
    final sportId = (sport['id'] ?? sport['slug'] ?? tournSport?['id'] ?? json['sportId'] ?? 'cricket').toString();
    final tournName = tourn != null ? (tourn['name'] ?? '').toString() : null;
    final venueName = (json['venue'] ?? json['city'] ?? 'Sports Venue').toString();
    final city = (json['city'] ?? '').toString();
    final state = (json['state'] ?? '').toString();

    final teams = (json['matchTeams'] as List?)?.whereType<Map>().toList() ?? [];
    String teamAName = 'Team A';
    String teamAId = 'team_1';
    String teamALogo = '🏏';
    String teamBName = 'Team B';
    String teamBId = 'team_2';
    String teamBLogo = '⚡';

    if (teams.isNotEmpty) {
      final t1 = teams[0]['team'] is Map ? teams[0]['team'] as Map : teams[0];
      teamAName = (t1['name'] ?? t1['teamName'] ?? 'Team A').toString();
      teamAId = (t1['id'] ?? 'team_1').toString();
      final l1 = (t1['logo'] ?? t1['logoUrl'] ?? t1['imageUrl'] ?? t1['avatar'])?.toString();
      if (l1 != null && l1.isNotEmpty) teamALogo = l1;
    }
    if (teams.length > 1) {
      final t2 = teams[1]['team'] is Map ? teams[1]['team'] as Map : teams[1];
      teamBName = (t2['name'] ?? t2['teamName'] ?? 'Team B').toString();
      teamBId = (t2['id'] ?? 'team_2').toString();
      final l2 = (t2['logo'] ?? t2['logoUrl'] ?? t2['imageUrl'] ?? t2['avatar'])?.toString();
      if (l2 != null && l2.isNotEmpty) teamBLogo = l2;
    } else if (title.contains(' vs ')) {
      final parts = title.split(' vs ');
      if (parts.length == 2) {
        teamAName = parts[0].trim();
        teamBName = parts[1].trim();
      }
    } else if (teamAName == 'Team A' && title.isNotEmpty && title != 'Sports Match') {
      teamAName = title;
      teamBName = 'TBD';
    }

    final schedStr = json['scheduledAt']?.toString();
    String schedDate = 'Upcoming';
    String startTime = '05:00 PM';
    bool isPastDate = false;
    if (schedStr != null && schedStr.isNotEmpty) {
      final parts = schedStr.split('T');
      if (parts.isNotEmpty) {
        schedDate = parts.first;
      }
      if (schedStr.contains('T')) {
        try {
          final dt = DateTime.parse(schedStr).toLocal();
          if (dt.isBefore(DateTime.now())) {
            isPastDate = true;
          }
          final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
          final period = dt.hour >= 12 ? 'PM' : 'AM';
          final minute = dt.minute.toString().padLeft(2, '0');
          startTime = '${hour.toString().padLeft(2, '0')}:$minute $period';
        } catch (_) {}
      }
    }

    final statusStr = (json['status'] ?? 'SCHEDULED').toString().toUpperCase();
    MatchStatus matchStatus = MatchStatus.scheduled;
    if (statusStr == 'ONGOING' || statusStr == 'LIVE') {
      matchStatus = MatchStatus.live;
    } else if (statusStr == 'COMPLETED' || statusStr == 'FINISHED' || isPastDate) {
      matchStatus = MatchStatus.completed;
    } else if (statusStr == 'CANCELLED') {
      matchStatus = MatchStatus.cancelled;
    }

    MatchScore? parsedScore;
    final scoreMap = json['score'] ?? json['currentScore'] ?? json['matchScore'];
    int hRuns = 0, hWkts = 0, aRuns = 0, aWkts = 0;
    double hOv = 0.0, aOv = 0.0;
    String summaryText = '';

    if (scoreMap is Map) {
      final s = Map<String, dynamic>.from(scoreMap);
      hRuns = (s['homeScore'] as num?)?.toInt() ?? (s['homeRuns'] as num?)?.toInt() ?? (s['teamARuns'] as num?)?.toInt() ?? 0;
      hWkts = (s['homeWickets'] as num?)?.toInt() ?? (s['teamAWickets'] as num?)?.toInt() ?? 0;
      hOv = (s['homeOvers'] as num?)?.toDouble() ?? (s['homeOversText'] != null ? double.tryParse(s['homeOversText'].toString()) : null) ?? 0.0;
      aRuns = (s['awayScore'] as num?)?.toInt() ?? (s['awayRuns'] as num?)?.toInt() ?? (s['teamBRuns'] as num?)?.toInt() ?? 0;
      aWkts = (s['awayWickets'] as num?)?.toInt() ?? (s['teamBWickets'] as num?)?.toInt() ?? 0;
      aOv = (s['awayOvers'] as num?)?.toDouble() ?? (s['awayOversText'] != null ? double.tryParse(s['awayOversText'].toString()) : null) ?? 0.0;
      summaryText = (s['statusText'] ?? s['summaryText'] ?? '').toString();
    } else if (teams.isNotEmpty) {
      final parseStr = (String? str) {
        if (str == null || str.isEmpty) return {'r': 0, 'w': 0, 'o': 0.0};
        final m = RegExp(r'^(\d+)(?:\/(\d+))?\s*(?:\(([\d.]+)\))?').firstMatch(str);
        if (m == null) return {'r': int.tryParse(str) ?? 0, 'w': 0, 'o': 0.0};
        return {
          'r': int.tryParse(m.group(1) ?? '0') ?? 0,
          'w': int.tryParse(m.group(2) ?? '0') ?? 0,
          'o': double.tryParse(m.group(3) ?? '0.0') ?? 0.0,
        };
      };
      final pA = parseStr(teams[0]['score']?.toString());
      final pB = teams.length > 1 ? parseStr(teams[1]['score']?.toString()) : {'r': 0, 'w': 0, 'o': 0.0};

      hRuns = pA['r'] as int; hWkts = pA['w'] as int; hOv = pA['o'] as double;
      aRuns = pB['r'] as int; aWkts = pB['w'] as int; aOv = pB['o'] as double;
    }

    final lowerSport = sportName.toLowerCase();
    final isCricket = lowerSport.contains('cricket');
    final isGoalSport = lowerSport.contains('foot') ||
        lowerSport.contains('soccer') ||
        lowerSport.contains('hockey');

    // Check explicit result stored on MatchTeam or custom Result: line in Match.description
    final rawDesc = (json['description'] ?? '').toString();
    final savedResultMatch = RegExp(
      r'^Result:\s*(.+)$',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(rawDesc);
    final savedCustomResult = savedResultMatch?.group(1)?.trim() ?? '';
    if (savedCustomResult.isNotEmpty) {
      summaryText = savedCustomResult;
    }

    final t1Result = teams.isNotEmpty ? (teams[0]['result'] ?? '').toString().toUpperCase() : '';
    final t2Result = teams.length > 1 ? (teams[1]['result'] ?? '').toString().toUpperCase() : '';
    final hasScore = hRuns > 0 || aRuns > 0 || hWkts > 0 || aWkts > 0 || hOv > 0 || aOv > 0 || scoreMap != null;

    if (summaryText.isEmpty ||
        summaryText.contains('Batting Team') ||
        summaryText.contains('Home team') ||
        summaryText.contains('Away team')) {
      if (isCricket) {
        if (matchStatus == MatchStatus.completed) {
          final margin = (hRuns - aRuns).abs();
          final wRemA = (10 - hWkts).clamp(0, 10);
          final wRemB = (10 - aWkts).clamp(0, 10);
          if (t1Result == 'WIN' || (t2Result != 'WIN' && hRuns > aRuns)) {
            summaryText = margin > 0
                ? '$teamAName won by $margin run${margin == 1 ? '' : 's'}!'
                : (wRemA > 0 ? '$teamAName won by $wRemA wicket${wRemA == 1 ? '' : 's'}!' : '$teamAName won!');
          } else if (t2Result == 'WIN' || aRuns > hRuns) {
            summaryText = wRemB > 0
                ? '$teamBName won by $wRemB wicket${wRemB == 1 ? '' : 's'}!'
                : (margin > 0 ? '$teamBName won by $margin run${margin == 1 ? '' : 's'}!' : '$teamBName won!');
          } else {
            summaryText = 'Match Tied!';
          }
        } else if (aOv > 0 || aRuns > 0) {
          final target = hRuns + 1;
          if (aRuns >= target) {
            final wRem = (10 - aWkts).clamp(0, 10);
            summaryText = '$teamBName won by $wRem wicket${wRem == 1 ? '' : 's'}!';
          } else if (aWkts >= 10 || aOv >= 20.0) {
            final margin = hRuns - aRuns;
            if (margin > 0) {
              summaryText = '$teamAName won by $margin run${margin == 1 ? '' : 's'}!';
            } else if (margin == 0) {
              summaryText = 'Match Tied!';
            }
          } else {
            final runsNeeded = target - aRuns;
            summaryText = '$teamBName need $runsNeeded run${runsNeeded == 1 ? '' : 's'} to win';
          }
        } else if (hRuns > 0 || hOv > 0) {
          summaryText = '1st Innings in progress';
        }
      } else if (hasScore) {
        final unit = isGoalSport ? 'goal' : 'point';
        final diff = (hRuns - aRuns).abs();
        if (matchStatus == MatchStatus.completed) {
          if (t1Result == 'WIN' || (t2Result != 'WIN' && hRuns > aRuns)) {
            summaryText = diff > 0
                ? '$teamAName won by $diff $unit${diff == 1 ? '' : 's'}!'
                : '$teamAName won!';
          } else if (t2Result == 'WIN' || aRuns > hRuns) {
            summaryText = diff > 0
                ? '$teamBName won by $diff $unit${diff == 1 ? '' : 's'}!'
                : '$teamBName won!';
          } else {
            summaryText = 'Match Tied!';
          }
        } else if (hRuns > aRuns) {
          summaryText = '$teamAName leading by $diff $unit${diff == 1 ? '' : 's'}';
        } else if (aRuns > hRuns) {
          summaryText = '$teamBName leading by $diff $unit${diff == 1 ? '' : 's'}';
        } else {
          summaryText = 'Scores level';
        }
      }
    }

    if (hasScore) {
      if (isCricket) {
        parsedScore = CricketScore(
          homeRuns: hRuns,
          homeWickets: hWkts,
          homeOvers: hOv,
          awayRuns: aRuns,
          awayWickets: aWkts,
          awayOvers: aOv,
          currentInnings: aOv > 0 || aRuns > 0 ? 2 : 1,
          summaryText: summaryText,
        );
      } else {
        parsedScore = GenericScore(
          sportId: sportId,
          homeScoreText: '$hRuns',
          awayScoreText: '$aRuns',
          statusSummaryText: summaryText,
        );
      }
    }

    return SportsMatch(
      id: id,
      tournamentId: json['tournamentId']?.toString(),
      tournamentName: tournName,
      sportId: sportId,
      sportName: sportName,
      teamAId: teamAId,
      teamAName: teamAName,
      teamALogo: teamALogo,
      teamBId: teamBId,
      teamBName: teamBName,
      teamBLogo: teamBLogo,
      venueId: 'venue_$id',
      venueName: venueName,
      venueAddress: [venueName, city, state].where((s) => s.isNotEmpty).join(', '),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 26.8530,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 75.7684,
      scheduledDate: schedDate,
      startTime: startTime,
      endTime: '08:30 PM',
      matchType: json['tournamentId'] != null ? MatchType.tournament : MatchType.league,
      round: FixtureRound.groupStage,
      status: matchStatus,
      score: parsedScore,
      events: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<List<SportsMatch>> getMatches({
    String? sportId,
    String? city,
    String? status,
    String? matchType,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': 50,
      };
      if (sportId != null && sportId.isNotEmpty) queryParams['sportId'] = sportId;
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (matchType != null && matchType.isNotEmpty) queryParams['matchType'] = matchType;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final res = await _apiClient.get('/matches', queryParameters: queryParams);
      final rawList = _unwrapList(res);

      return rawList
          .whereType<Map>()
          .map((m) => _mapJsonToMatch(Map<String, dynamic>.from(m)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsMatch?> getMatchById(String id) async {
    try {
      final res = await _apiClient.get('/matches/$id');
      final obj = _unwrapObject(res);
      if (obj == null) return null;
      return _mapJsonToMatch(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<void> registerPlayer(String matchId) async {
    try {
      await _apiClient.post('/matches/$matchId/register');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<void> cancelRegistration(String matchId) async {
    try {
      await _apiClient.delete('/matches/$matchId/register');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  bool followMatch(String userId, String matchId) {
    _followed.add(matchId);
    return true;
  }

  @override
  bool unfollowMatch(String userId, String matchId) {
    _followed.remove(matchId);
    return true;
  }

  @override
  bool isMatchFollowed(String userId, String matchId) {
    return _followed.contains(matchId);
  }

  @override
  List<String> getFollowedMatchIds(String userId) {
    return _followed.toList();
  }
}
