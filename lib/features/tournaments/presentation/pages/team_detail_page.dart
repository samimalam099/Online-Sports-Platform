import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_providers.dart';

class TeamDetailPage extends ConsumerWidget {
  final String teamId;

  const TeamDetailPage({super.key, required this.teamId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamAsync = ref.watch(teamDetailsProvider(teamId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Roster'),
      ),
      body: teamAsync.when(
        data: (team) {
          if (team == null) {
            return const Center(child: Text('Team not found.'));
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
                              Text('Captain: ${team.captainName}',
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
                Text('Squad Roster (${team.players.length} Players)',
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
                            '${player.position} • ${player.skillLevel} (${player.experienceYears} yrs exp)'),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
