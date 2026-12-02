import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerStatisticsPage extends ConsumerWidget {
  final String tournamentId;
  const PlayerStatisticsPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(tournamentPlayerStatsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Player Statistics'))),
      body: statsAsync.when(
        data: (stats) {
          if (stats.isEmpty) {
            return Center(child: Text(context.tr('No player statistics logged.')));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              final p = stats[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(p.playerAvatar),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.playerName,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            Text(
                                context.tr('Matches: {matches} • W: {wins} - L: {losses}', {'matches': '${p.matches}', 'wins': '${p.wins}', 'losses': '${p.losses}'})),
                            const SizedBox(height: 6),
                            Text(
                              'Sport Performance: ${p.sportMetrics.entries.map((e) => "${e.key}: ${e.value}").join(" • ")}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}
