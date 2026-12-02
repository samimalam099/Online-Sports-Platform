import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../matches/presentation/widgets/match_card.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentFixturesPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentFixturesPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fixturesAsync = ref.watch(tournamentFixturesProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.tournaments),
        title: Text(context.tr('Tournament Fixtures & Schedule')),
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard_rounded),
            tooltip: context.tr('Points Table & Standings'),
            onPressed: () => context.push('/tournaments/$tournamentId/standings'),
          ),
          IconButton(
            icon: const Icon(Icons.groups_rounded),
            tooltip: context.tr('View Registered Teams & Players'),
            onPressed: () => context.push('/tournament/$tournamentId/teams'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Navigation Banner to Teams & Player Details
          Container(
            width: double.infinity,
            margin: AppSpacing.insetAllMd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withAlpha(50)),
            ),
            child: Row(
              children: [
                const Icon(Icons.groups_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Registered Teams & Players'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        context.tr('View player names, ages, roles & contact details'),
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push('/tournament/$tournamentId/teams'),
                  child: Text(context.tr('View All')),
                ),
              ],
            ),
          ),

          Expanded(
            child: fixturesAsync.when(
              data: (fixtures) {
                if (fixtures.isEmpty) {
                  return Center(
                      child: Text(context.tr('No fixtures scheduled yet.')));
                }

                return ListView.separated(
                  padding: AppSpacing.insetAllMd,
                  itemCount: fixtures.length,
                  separatorBuilder: (_, __) => AppSpacing.gapMd,
                  itemBuilder: (context, index) {
                    return MatchCard(match: fixtures[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }
}
