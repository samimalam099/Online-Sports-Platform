import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_providers.dart';

class TournamentDetailPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentDetailPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tournAsync = ref.watch(tournamentDetailsProvider(tournamentId));
    final followedTournaments = ref.watch(followedTournamentsProvider);
    final isFollowed = followedTournaments.contains(tournamentId);

    return Scaffold(
      body: tournAsync.when(
        data: (tourn) {
          if (tourn == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Tournament not found.')),
            );
          }

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      tourn.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    background: Image.network(
                      tourn.coverImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.primary.withAlpha(40),
                        child: const Icon(Icons.emoji_events_rounded,
                            size: 64, color: AppColors.primary),
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(
                        isFollowed
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_border_rounded,
                        color: isFollowed ? AppColors.primary : Colors.white,
                      ),
                      onPressed: () {
                        ref
                            .read(followedTournamentsProvider.notifier)
                            .toggleFollow(tournamentId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFollowed
                                ? 'Unfollowed tournament updates.'
                                : 'Following tournament! You will receive fixture announcements.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ];
            },
            body: SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Organizer & Verification Banner
                  Card(
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primary.withAlpha(30),
                            child: Text(tourn.organizer.logo,
                                style: const TextStyle(fontSize: 20)),
                          ),
                          AppSpacing.gapMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      tourn.organizer.name,
                                      style: AppTypography.h3,
                                    ),
                                    if (tourn.organizer.isVerified) ...[
                                      AppSpacing.gapXs,
                                      const Icon(Icons.verified_rounded,
                                          size: 16, color: AppColors.primary),
                                    ],
                                  ],
                                ),
                                Text(
                                  'Organized ${tourn.organizer.tournamentsOrganized} Tournaments',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.lightTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapMd,

                  // Quick Action Tabs Bar
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                          ),
                          icon: const Icon(Icons.table_chart_rounded, size: 14),
                          label: const Text('Fixtures',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () => context
                              .push('/tournament/$tournamentId/fixtures'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                          ),
                          icon: const Icon(Icons.leaderboard_rounded, size: 14),
                          label: const Text('Standings',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () => context
                              .push('/tournament/$tournamentId/standings'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                          ),
                          icon: const Icon(Icons.groups_rounded, size: 14),
                          label: const Text('Teams',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () =>
                              context.push('/tournament/$tournamentId/teams'),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapLg,

                  // Tournament Description & Overview
                  Text('About Tournament', style: AppTypography.h2),
                  AppSpacing.gapSm,
                  Text(tourn.description, style: theme.textTheme.bodyMedium),
                  AppSpacing.gapLg,

                  // Tournament Rules
                  Text('Rules & Format', style: AppTypography.h2),
                  AppSpacing.gapSm,
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.insetAllMd,
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(tourn.rulesSummary,
                        style: theme.textTheme.bodyMedium),
                  ),
                  AppSpacing.gapLg,

                  // Announcements Section
                  if (tourn.announcements.isNotEmpty) ...[
                    Text('Announcements', style: AppTypography.h2),
                    AppSpacing.gapSm,
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: tourn.announcements.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (context, i) {
                        final ann = tourn.announcements[i];
                        return Card(
                          color: ann.priority == 'warning'
                              ? Colors.orange.withAlpha(20)
                              : null,
                          child: ListTile(
                            leading: Icon(
                              ann.priority == 'warning'
                                  ? Icons.warning_amber_rounded
                                  : Icons.campaign_rounded,
                              color: ann.priority == 'warning'
                                  ? Colors.orange
                                  : AppColors.primary,
                            ),
                            title: Text(ann.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(ann.message),
                          ),
                        );
                      },
                    ),
                    AppSpacing.gapLg,
                  ],
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      bottomNavigationBar: tournAsync.asData?.value != null
          ? Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(30),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          context.push('/tournament/$tournamentId/standings');
                        },
                        icon: const Icon(Icons.leaderboard_rounded, size: 16),
                        label: const Text('Points Table', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          context.push('/tournament/$tournamentId/fixtures');
                        },
                        icon: const Icon(Icons.sports_soccer_rounded, size: 16),
                        label: const Text('Matches & Scores', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
