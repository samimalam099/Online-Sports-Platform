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
      // Stream controller ready for real-time match events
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
