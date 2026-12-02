import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerRecordsPage extends ConsumerWidget {
  const PlayerRecordsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(playerPersonalRecordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Personal Milestone Records')),
      ),
      body: recordsAsync.when(
        data: (records) {
          if (records.isEmpty) {
            return Center(
                child: Text(context.tr('No verified personal records achieved yet.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllLg,
            itemCount: records.length,
            itemBuilder: (context, index) {
              final r = records[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.emoji_events_rounded,
                      color: Colors.amber, size: 36),
                  title: Text(r.metric, style: AppTypography.subtitle1),
                  subtitle: Text(
                      'Achieved on: ${r.achievedAt.toString().split(' ')[0]} • Source: ${r.source}'),
                  trailing: Text(
                    '${r.value} ${r.unit}',
                    style: AppTypography.subtitle1.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading records: {err}', {'err': '$err'}))),
      ),
    );
  }
}
