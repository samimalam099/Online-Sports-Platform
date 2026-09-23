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
  int _homeScore = 185;
  int _homeWickets = 4;
  int _awayScore = 142;
  int _awayWickets = 8;
  String _overs = '18.2';
  String _statusMessage = 'Jaipur Royals leading by 43 runs';
  bool _isSaving = false;

  Future<void> _updateScore() async {
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(tournamentRepositoryProvider);
      await repo.updateMatchLiveScore(
        matchId: widget.matchId,
        sportId: 'cricket',
        homeScoreText: '$_homeScore/$_homeWickets (20.0)',
        awayScoreText: '$_awayScore/$_awayWickets ($_overs)',
        statusText: _statusMessage,
        homePoints: 2,
        awayPoints: 0,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Live score updated successfully!'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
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
        title: Text(isOrganizer ? 'Live Scoring - ${widget.matchId}' : 'Match Center - ${widget.matchId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: Padding(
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
                          ? 'OFFICIAL SCORING DESK (ORGANIZER)'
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
                            const Text('Home Team',
                                style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text('$_homeScore/$_homeWickets',
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          ],
                        ),
                        const Text('VS',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber)),
                        Column(
                          children: [
                            const Text('Away Team',
                                style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text('$_awayScore/$_awayWickets',
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text('($_overs overs)',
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
                child: Text('Quick Score Increments',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => setState(() => _awayScore += 1),
                    child: const Text('+1 Run'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _awayScore += 4),
                    child: const Text('+4 Four'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _awayScore += 6),
                    child: const Text('+6 Six'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _awayWickets += 1),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('+Wicket',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _updateScore,
                  icon: const Icon(Icons.send),
                  label: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Publish Score Update'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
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
