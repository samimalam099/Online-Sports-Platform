import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_management_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerTournamentDashboardPage extends ConsumerWidget {
  const PlayerTournamentDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(activePlayerIdProvider);
    const competitionId = 'tourn_1';

    final fixturesAsync = ref.watch(competitionFixturesProvider(competitionId));
    final standingsAsync =
        ref.watch(competitionStandingsProvider(competitionId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Tournaments & Matches')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: AppColors.primary,
              child: Padding(
                padding: AppSpacing.insetAllLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('JAIPUR LOCAL CRICKET CUP 2026'),
                      style:
                          AppTypography.heading3.copyWith(color: Colors.white),
                    ),
                    AppSpacing.gapXs,
                    Text(context.tr('Registered Team: Jaipur Royals CC'),
                        style: AppTypography.subtitle1
                            .copyWith(color: Colors.white70)),
                    AppSpacing.gapSm,
                    Chip(
                      label: Text(context.tr('REGISTRATION CONFIRMED')),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Upcoming Fixtures & Matches'), style: AppTypography.heading3),
            AppSpacing.gapSm,
            fixturesAsync.when(
              data: (fixtures) {
                return Column(
                  children: fixtures.map((f) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.sports_cricket_rounded,
                            color: AppColors.primary),
                        title: Text(
                            context.tr('{homeParticipantName} vs {awayParticipantName}', {'homeParticipantName': '${f.homeParticipantName}', 'awayParticipantName': '${f.awayParticipantName}'})),
                        subtitle: Text('${f.round} • ${f.venueName}'),
                        trailing: Chip(
                          label: Text(f.status.name.toUpperCase()),
                          backgroundColor: Colors.green.withAlpha(30),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading fixtures: {err}', {'err': '$err'})),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Points Table & Standings'), style: AppTypography.heading3),
            AppSpacing.gapSm,
            standingsAsync.when(
              data: (standings) {
                return Column(
                  children: standings.map((s) {
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Text('#${s.rank}',
                              style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(s.participantName),
                        subtitle:
                            Text('P: ${s.played} | W: ${s.won} | L: ${s.lost}'),
                        trailing: Text(context.tr('{points} PTS', {'points': '${s.points}'}),
                            style: AppTypography.subtitle1),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading standings: {err}', {'err': '$err'})),
            ),
          ],
        ),
      ),
    );
  }
}
