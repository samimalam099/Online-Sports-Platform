import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../providers/tournament_providers.dart';

class LiveMatchScoringPage extends ConsumerStatefulWidget {
  final String matchId;
  const LiveMatchScoringPage({super.key, required this.matchId});

  @override
  ConsumerState<LiveMatchScoringPage> createState() =>
      _LiveMatchScoringPageState();
}

class _LiveMatchScoringPageState extends ConsumerState<LiveMatchScoringPage> {
  int _homeScore = 0;
  int _homeWickets = 0;
  String _homeOvers = '0.0';

  int _awayScore = 0;
  int _awayWickets = 0;
  String _awayOvers = '0.0';

  String _homeTeamName = 'Home Team';
  String _awayTeamName = 'Away Team';
  String _statusMessage = 'Live Scorecard';
  String? _lastEventId;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadScorecard();
  }

  Future<void> _loadScorecard() async {
    setState(() => _isLoading = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final scorecard = await remoteDs.getLiveScorecard(widget.matchId);

      if (!mounted) return;

      final score = scorecard['score'] is Map ? scorecard['score'] as Map : {};
      final teams = scorecard['teams'] is List ? scorecard['teams'] as List : [];
      final recentEvents = scorecard['recentEvents'] is List ? scorecard['recentEvents'] as List : [];

      setState(() {
        _homeScore = score['homeScore'] ?? 0;
        _awayScore = score['awayScore'] ?? 0;
        _homeWickets = score['homeWickets'] ?? 0;
        _awayWickets = score['awayWickets'] ?? 0;
        _homeOvers = (score['homeOvers'] ?? '0.0').toString();
        _awayOvers = (score['awayOvers'] ?? '0.0').toString();
        _statusMessage = (score['statusText'] ?? scorecard['status'] ?? 'Live Match').toString();

        if (teams.isNotEmpty && teams[0] is Map) {
          _homeTeamName = (teams[0]['name'] ?? 'Home Team').toString();
        }
        if (teams.length > 1 && teams[1] is Map) {
          _awayTeamName = (teams[1]['name'] ?? 'Away Team').toString();
        }

        if (recentEvents.isNotEmpty && recentEvents[0] is Map) {
          _lastEventId = recentEvents[0]['id']?.toString();
        }

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendScoringEvent(String eventType, int eventValue, {String? extraType}) async {
    setState(() => _isSaving = true);
    final clientEventId = '${widget.matchId}_${DateTime.now().millisecondsSinceEpoch}';

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final res = await remoteDs.postMatchEvent(
        matchId: widget.matchId,
        eventType: eventType,
        eventValue: eventValue,
        clientEventId: clientEventId,
        metadata: extraType != null ? {'extraType': extraType} : null,
      );

      if (!mounted) return;

      if (res['score'] is Map) {
        final score = res['score'] as Map;
        setState(() {
          _homeScore = score['homeScore'] ?? _homeScore;
          _awayScore = score['awayScore'] ?? _awayScore;
          _homeWickets = score['homeWickets'] ?? _homeWickets;
          _awayWickets = score['awayWickets'] ?? _awayWickets;
          _homeOvers = (score['homeOvers'] ?? _homeOvers).toString();
          _awayOvers = (score['awayOvers'] ?? _awayOvers).toString();
          _statusMessage = (score['statusText'] ?? _statusMessage).toString();
          if (res['eventId'] != null) {
            _lastEventId = res['eventId'].toString();
          }
        });
      } else {
        await _loadScorecard();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scoring event ($eventType +$eventValue) recorded!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update score: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _undoLastEvent() async {
    if (_lastEventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No recent scoring event to undo')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.undoMatchEvent(
        matchId: widget.matchId,
        eventId: _lastEventId!,
      );

      if (!mounted) return;
      await _loadScorecard();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Last scoring event reversed successfully!'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Undo failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOrganizer = ref.watch(organizerAuthStateProvider).isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: Text(isOrganizer ? 'Live Scoring Hub' : 'Match Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadScorecard,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    color: Colors.blue.shade900,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            isOrganizer
                                ? 'OFFICIAL PLAYXERA SCORING DESK'
                                : 'LIVE MATCH SCORECARD (READ ONLY)',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(_homeTeamName,
                                      style: const TextStyle(color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text('$_homeScore/$_homeWickets',
                                      style: const TextStyle(
                                          fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  Text('($_homeOvers ov)',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.white70)),
                                ],
                              ),
                              const Text('VS',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber)),
                              Column(
                                children: [
                                  Text(_awayTeamName,
                                      style: const TextStyle(color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text('$_awayScore/$_awayWickets',
                                      style: const TextStyle(
                                          fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  Text('($_awayOvers ov)',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.white70)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(_statusMessage,
                              style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.amberAccent)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (isOrganizer) ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Live Scoring Controls',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('RUN', 1),
                          child: const Text('+1 Run'),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('RUN', 2),
                          child: const Text('+2 Runs'),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('FOUR', 4),
                          child: const Text('+4 Four'),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('SIX', 6),
                          child: const Text('+6 Six'),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('EXTRA', 1, extraType: 'WIDE'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                          child: const Text('Wide (+1)', style: TextStyle(color: Colors.white)),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('EXTRA', 1, extraType: 'NO_BALL'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                          child: const Text('No Ball (+1)', style: TextStyle(color: Colors.white)),
                        ),
                        ElevatedButton(
                          onPressed: _isSaving ? null : () => _sendScoringEvent('WICKET', 0),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text('+Wicket', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving ? null : _undoLastEvent,
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: const Text('Undo Last Ball'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : _loadScorecard,
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: const Text('Sync Backend'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withAlpha(40)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: Colors.blue),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Live scores are updated in real-time by the official tournament organizer. Player edit controls are disabled.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ],
              ),
            ),
    );
  }
}
