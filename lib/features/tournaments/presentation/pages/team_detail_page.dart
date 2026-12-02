import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TeamDetailPage extends ConsumerWidget {
  final String teamId;

  const TeamDetailPage({super.key, required this.teamId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamAsync = ref.watch(teamDetailsProvider(teamId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Team Roster')),
      ),
      body: teamAsync.when(
        data: (team) {
          if (team == null) {
            return Center(child: Text(context.tr('Team not found.')));
          }

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Team Header Banner
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Row(
                      children: [
                        Text(team.logo, style: const TextStyle(fontSize: 48)),
                        AppSpacing.gapMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(team.name, style: AppTypography.h2),
                                  if (team.isVerified) ...[
                                    AppSpacing.gapXs,
                                    const Icon(Icons.verified_rounded,
                                        size: 18, color: AppColors.primary),
                                  ],
                                ],
                              ),
                              Text(
                                '${team.sportName} • ${team.city}, ${team.state}',
                                style: AppTypography.caption
                                    .copyWith(color: AppColors.lightTextMuted),
                              ),
                              AppSpacing.gapXs,
                              Text(context.tr('Captain: {captainName}', {'captainName': '${team.captainName}'}),
                                  style: AppTypography.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Squad Roster Section
                Text(context.tr('Squad Roster ({length} Players)', {'length': '${team.players.length}'}),
                    style: AppTypography.h2),
                AppSpacing.gapSm,
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: team.players.length,
                  separatorBuilder: (_, __) => AppSpacing.gapSm,
                  itemBuilder: (context, index) {
                    final player = team.players[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(player.avatar),
                          child: Text(player.name.substring(0, 1)),
                        ),
                        title: Text(player.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            context.tr('{position} • {skillLevel} ({experienceYears} yrs exp)', {'position': '${player.position}', 'skillLevel': '${player.skillLevel}', 'experienceYears': '${player.experienceYears}'})),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}
