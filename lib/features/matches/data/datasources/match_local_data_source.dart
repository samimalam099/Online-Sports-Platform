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
    _matches.addAll([
      SportsMatch(
        id: 'match_1',
        tournamentId: 'tourn_1',
        tournamentName: 'Jaipur Local Cricket Cup',
        sportId: 'cricket',
        sportName: 'Cricket',
        teamAId: 'team_1',
        teamAName: 'Demo Warriors',
        teamALogo: '🏏',
        teamBId: 'team_2',
        teamBName: 'Demo Strikers',
        teamBLogo: '⚡',
        venueId: 'venue_1',
        venueName: 'Demo Sports Ground',
        venueAddress: 'Mansarovar, Jaipur, Rajasthan',
        latitude: 26.8530,
        longitude: 75.7684,
        scheduledDate: '2026-08-26',
        startTime: '05:00 PM',
        endTime: '08:30 PM',
        matchType: MatchType.league,
        round: FixtureRound.groupStage,
        status: MatchStatus.live,
        score: const CricketScore(
          homeRuns: 145,
          homeWickets: 7,
          homeOvers: 20.0,
          awayRuns: 142,
          awayWickets: 6,
          awayOvers: 19.2,
          currentInnings: 2,
          targetRuns: 146,
          summaryText: 'Demo Strikers need 4 runs in 4 balls',
        ),
        events: [
          MatchEvent(
            id: 'evt_1',
            matchId: 'match_1',
            timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
            eventType: 'boundary_SIX',
            teamId: 'team_2',
            playerId: 'p_201',
            playerName: 'Karan Patel',
            metadata: {'runs': 6, 'commentary': 'SIX! Smashed over long-on!'},
          ),
          MatchEvent(
            id: 'evt_2',
            matchId: 'match_1',
            timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
            eventType: 'wicket',
            teamId: 'team_2',
            playerId: 'p_202',
            playerName: 'Aman Verma',
            metadata: {'dismissal': 'bowled', 'bowler': 'Rahul Sharma'},
          ),
        ],
        createdAt: DateTime(2026, 8, 1),
        updatedAt: DateTime.now(),
      ),
      SportsMatch(
        id: 'match_2',
        tournamentId: 'tourn_1',
        tournamentName: 'Jaipur Local Cricket Cup',
        sportId: 'cricket',
        sportName: 'Cricket',
        teamAId: 'team_3',
        teamAName: 'Jaipur Super Kings',
        teamALogo: '🦁',
        teamBId: 'team_4',
        teamBName: 'Pink City Royals',
        teamBLogo: '👑',
        venueId: 'venue_1',
        venueName: 'Demo Sports Ground',
        venueAddress: 'Mansarovar, Jaipur, Rajasthan',
        latitude: 26.8530,
        longitude: 75.7684,
        scheduledDate: '2026-08-27',
        startTime: '04:00 PM',
        endTime: '07:30 PM',
        matchType: MatchType.tournament,
        round: FixtureRound.quarterFinal,
        status: MatchStatus.scheduled,
        createdAt: DateTime(2026, 8, 1),
        updatedAt: DateTime.now(),
      ),
      SportsMatch(
        id: 'match_3',
        tournamentId: 'tourn_2',
        tournamentName: 'Capital Football Trophy',
        sportId: 'football',
        sportName: 'Football',
        teamAId: 'team_5',
        teamAName: 'Delhi United FC',
        teamALogo: '⚽',
        teamBId: 'team_6',
        teamBName: 'Capital City FC',
        teamBLogo: '🦅',
        venueId: 'venue_2',
        venueName: 'JLN Sports Complex',
        venueAddress: 'Lodhi Road, New Delhi',
        latitude: 28.5828,
        longitude: 77.2344,
        scheduledDate: '2026-08-26',
        startTime: '06:30 PM',
        endTime: '08:15 PM',
        matchType: MatchType.league,
        round: FixtureRound.groupStage,
        status: MatchStatus.live,
        score: const FootballScore(
          homeGoals: 2,
          awayGoals: 1,
          halftimeHomeGoals: 1,
          halftimeAwayGoals: 0,
          matchMinute: 78,
        ),
        events: [
          MatchEvent(
            id: 'evt_3',
            matchId: 'match_3',
            timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
            eventType: 'goal',
            teamId: 'team_5',
            playerId: 'p_301',
            playerName: 'Sunil Kumar',
            metadata: {'minute': 66, 'type': 'Header Goal'},
          ),
        ],
        createdAt: DateTime(2026, 8, 5),
        updatedAt: DateTime.now(),
      ),
      SportsMatch(
        id: 'match_4',
        tournamentId: 'tourn_3',
        tournamentName: 'All India Badminton Championship',
        sportId: 'badminton',
        sportName: 'Badminton',
        teamAId: 'team_7',
        teamAName: 'Vikram Rathore',
        teamALogo: '🏸',
        teamBId: 'team_8',
        teamBName: 'Ananya Deshmukh',
        teamBLogo: '🎯',
        venueId: 'venue_3',
        venueName: 'Indira Gandhi Indoor Stadium',
        venueAddress: 'ITO, New Delhi',
        latitude: 28.6271,
        longitude: 77.2472,
        scheduledDate: '2026-08-25',
        startTime: '02:00 PM',
        endTime: '03:15 PM',
        matchType: MatchType.tournament,
        round: FixtureRound.finalMatch,
        status: MatchStatus.completed,
        score: const TennisScore(
          setScores: ['21-18', '19-21', '21-16'],
        ),
        createdAt: DateTime(2026, 8, 10),
        updatedAt: DateTime.now(),
      ),
    ]);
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
