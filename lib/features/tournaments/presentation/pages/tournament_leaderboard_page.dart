import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tournament_providers.dart';

class TournamentLeaderboardPage extends ConsumerWidget {
  final String tournamentId;
  const TournamentLeaderboardPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync =
        ref.watch(tournamentLeaderboardProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Tournament Leaderboard')),
      body: leaderboardAsync.when(
        data: (leaderboard) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Top Players',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...leaderboard.topPlayers.map((p) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(p.playerAvatar),
                    ),
                    title: Text(p.playerName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Matches: ${p.matches} • W: ${p.wins} - L: ${p.losses}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Metrics: ${p.sportMetrics}',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              const Text('Top Teams',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...leaderboard.topTeams.map((t) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading:
                        Text(t.teamLogo, style: const TextStyle(fontSize: 24)),
                    title: Text(t.teamName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Played: ${t.matches} • W: ${t.wins} - D: ${t.draws} - L: ${t.losses}'),
                    trailing: Text('${t.points} PTS',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blue)),
                  ),
                );
              }),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
