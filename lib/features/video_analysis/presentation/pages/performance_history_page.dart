import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PerformanceHistoryPage extends ConsumerWidget {
  final String playerId;

  const PerformanceHistoryPage({
    super.key,
    this.playerId = 'player_1',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotsAsync = ref.watch(performanceSnapshotsProvider(playerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Performance Snapshots & History')),
      ),
      body: snapshotsAsync.when(
        data: (snapshots) {
          if (snapshots.isEmpty) {
            return Center(
                child:
                    Text(context.tr('No historical performance snapshots recorded yet.')));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: snapshots.length,
            itemBuilder: (context, index) {
              final snapshot = snapshots[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.analytics, color: Colors.blue),
                  title: Text(snapshot.metric,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      context.tr('Recorded on {day}/{month}/{year}', {'day': '${snapshot.createdAt.day}', 'month': '${snapshot.createdAt.month}', 'year': '${snapshot.createdAt.year}'})),
                  trailing: Text(
                    snapshot.value.toStringAsFixed(1),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, s) => Center(child: Text(context.tr('Error loading history: {err}', {'err': '$err'}))),
      ),
    );
  }
}
