import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentLeaderboardPage extends ConsumerWidget {
  final String tournamentId;
  const TournamentLeaderboardPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync =
        ref.watch(tournamentLeaderboardProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Tournament Leaderboard'))),
      body: leaderboardAsync.when(
        data: (leaderboard) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(context.tr('Top Players'),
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
                        context.tr('Matches: {matches} • W: {wins} - L: {losses}', {'matches': '${p.matches}', 'wins': '${p.wins}', 'losses': '${p.losses}'})),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        context.tr('Metrics: {sportMetrics}', {'sportMetrics': '${p.sportMetrics}'}),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              Text(context.tr('Top Teams'),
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
                        context.tr('Played: {matches} • W: {wins} - D: {draws} - L: {losses}', {'matches': '${t.matches}', 'wins': '${t.wins}', 'draws': '${t.draws}', 'losses': '${t.losses}'})),
                    trailing: Text(context.tr('{points} PTS', {'points': '${t.points}'}),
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
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}
