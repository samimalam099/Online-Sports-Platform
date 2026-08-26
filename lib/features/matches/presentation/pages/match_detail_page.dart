import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/match_providers.dart';
import '../widgets/live_scoreboard_widget.dart';

class MatchDetailPage extends ConsumerWidget {
  final String matchId;

  const MatchDetailPage({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final matchAsync = ref.watch(matchDetailsProvider(matchId));
    final liveUpdateAsync = ref.watch(liveMatchStreamProvider(matchId));
    final followedMatches = ref.watch(followedMatchesProvider);
    final isFollowed = followedMatches.contains(matchId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Details'),
        actions: [
          IconButton(
            icon: Icon(
              isFollowed
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: isFollowed ? AppColors.primary : null,
            ),
            onPressed: () {
              ref.read(followedMatchesProvider.notifier).toggleFollow(matchId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFollowed
                      ? 'Unfollowed match notifications.'
                      : 'Following match! You will receive live score notifications.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: matchAsync.when(
        data: (match) {
          if (match == null) {
            return const Center(child: Text('Match not found.'));
          }

          // Use live update if available and match is live
          final currentMatch = match.isLive
              ? liveUpdateAsync.maybeWhen(
                  data: (update) => match.copyWith(score: update.score),
                  orElse: () => match,
                )
              : match;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tournament & Round Tag
                if (currentMatch.tournamentName != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 16, color: AppColors.primary),
                      AppSpacing.gapXs,
                      Text(
                        '${currentMatch.tournamentName} • ${currentMatch.round.label}',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                ],

                // Live Scoreboard Widget
                LiveScoreboardWidget(match: currentMatch),
                AppSpacing.gapLg,

                // Match Meta Info Card
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.calendar_month_rounded,
                              color: AppColors.primary),
                          title: const Text('Date & Time'),
                          subtitle: Text(
                              '${currentMatch.scheduledDate} at ${currentMatch.startTime}'),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.stadium_rounded,
                              color: AppColors.primary),
                          title: Text(currentMatch.venueName),
                          subtitle: Text(currentMatch.venueAddress),
                          trailing: IconButton(
                            icon: const Icon(Icons.directions_rounded),
                            onPressed: () {
                              context.push(
                                '/map?lat=${currentMatch.latitude}&lng=${currentMatch.longitude}&title=${Uri.encodeComponent(currentMatch.venueName)}',
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Match Events Timeline
                Text('Match Commentary & Events', style: AppTypography.h2),
                AppSpacing.gapSm,
                if (currentMatch.events.isEmpty)
                  Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Text(
                      'No match events recorded yet.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: AppColors.lightTextMuted),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: currentMatch.events.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final event = currentMatch.events[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withAlpha(30),
                          child: const Icon(Icons.flash_on_rounded,
                              size: 18, color: AppColors.primary),
                        ),
                        title: Text(event.playerName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          event.metadata['commentary'] ?? event.eventType,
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
