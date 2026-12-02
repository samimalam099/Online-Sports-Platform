import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../presentation/providers/partner_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class OrganizerFixturesPage extends ConsumerWidget {
  const OrganizerFixturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const tournamentId = 'tourn_1';
    final fixturesAsync = ref.watch(organizerFixturesProvider(tournamentId));
    final teamsAsync = ref.watch(organizerTeamsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Tournament Fixtures Schedule')),
      ),
      floatingActionButton: teamsAsync.when(
        data: (teams) => FloatingActionButton.extended(
          onPressed: () {
            ref
                .read(organizerFixturesProvider(tournamentId).notifier)
                .generateRoundRobinFixtures(teams);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content:
                      Text(context.tr('Round Robin fixtures generated successfully!'))),
            );
          },
          icon: const Icon(Icons.auto_mode_rounded),
          label: Text(context.tr('Generate Fixtures')),
        ),
        loading: () => null,
        error: (_, __) => null,
      ),
      body: fixturesAsync.when(
        data: (fixtures) {
          if (fixtures.isEmpty) {
            return Center(
                child:
                    Text(context.tr('No fixtures generated yet. Tap Generate Fixtures.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: fixtures.length,
            itemBuilder: (context, index) {
              final f = fixtures[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(context.tr('ROUND {round}', {'round': '${f.round}'}),
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold)),
                            backgroundColor: AppColors.primary.withAlpha(20),
                          ),
                          Text(f.scheduledAt.toString().substring(0, 16),
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Text(
                              f.teamA,
                              style: AppTypography.h3,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Text(context.tr('VS'),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red)),
                          Expanded(
                            child: Text(
                              f.teamB,
                              style: AppTypography.h3,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading fixtures: {err}', {'err': '$err'}))),
      ),
    );
  }
}
