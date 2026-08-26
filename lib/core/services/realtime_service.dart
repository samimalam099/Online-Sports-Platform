import 'dart:async';
import '../../features/matches/domain/entities/match_event.dart';
import '../../features/matches/domain/entities/match_score.dart';

class LiveMatchUpdate {
  final String matchId;
  final MatchScore score;
  final MatchEvent? latestEvent;
  final String statusSummary;
  final DateTime timestamp;

  const LiveMatchUpdate({
    required this.matchId,
    required this.score,
    this.latestEvent,
    required this.statusSummary,
    required this.timestamp,
  });
}

abstract class RealtimeService {
  Future<void> connect();
  Future<void> disconnect();
  void subscribeToMatch(String matchId);
  void unsubscribeFromMatch(String matchId);
  Stream<LiveMatchUpdate> matchStream(String matchId);
}

class MockRealtimeService implements RealtimeService {
  final Map<String, StreamController<LiveMatchUpdate>> _matchControllers = {};
  final Map<String, Timer> _activeTimers = {};
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  @override
  Future<void> connect() async {
    _isConnected = true;
  }

  @override
  Future<void> disconnect() async {
    _isConnected = false;
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    _activeTimers.clear();
    for (final controller in _matchControllers.values) {
      await controller.close();
    }
    _matchControllers.clear();
  }

  @override
  void subscribeToMatch(String matchId) {
    if (!_matchControllers.containsKey(matchId)) {
      _matchControllers[matchId] =
          StreamController<LiveMatchUpdate>.broadcast();
    }

    if (!_activeTimers.containsKey(matchId)) {
      // Simulate live score tick every 5 seconds for subscribed match
      _activeTimers[matchId] =
          Timer.periodic(const Duration(seconds: 5), (timer) {
        if (!_isConnected) return;
        final controller = _matchControllers[matchId];
        if (controller != null && !controller.isClosed) {
          final update = LiveMatchUpdate(
            matchId: matchId,
            score: CricketScore(
              homeRuns: 152 + (timer.tick * 4),
              homeWickets: (timer.tick % 4),
              homeOvers: 18.0 + (timer.tick * 0.2),
              awayRuns: 148,
              awayWickets: 6,
              awayOvers: 20.0,
              currentInnings: 2,
              targetRuns: 149,
              summaryText:
                  'Demo Warriors need ${149 - (152 + timer.tick * 4)} runs',
            ),
            latestEvent: MatchEvent(
              id: 'evt_${timer.tick}',
              matchId: matchId,
              timestamp: DateTime.now(),
              eventType: 'boundary_FOUR',
              teamId: 'team_1',
              playerId: 'p_101',
              playerName: 'Rahul Sharma',
              metadata: {
                'runs': 4,
                'commentary': 'FOUR! Slashed over extra cover.'
              },
            ),
            statusSummary: 'LIVE ● In Progress',
            timestamp: DateTime.now(),
          );
          controller.add(update);
        }
      });
    }
  }

  @override
  void unsubscribeFromMatch(String matchId) {
    _activeTimers[matchId]?.cancel();
    _activeTimers.remove(matchId);
    _matchControllers[matchId]?.close();
    _matchControllers.remove(matchId);
  }

  @override
  Stream<LiveMatchUpdate> matchStream(String matchId) {
    if (!_matchControllers.containsKey(matchId)) {
      subscribeToMatch(matchId);
    }
    return _matchControllers[matchId]!.stream;
  }
}
