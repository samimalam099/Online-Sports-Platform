import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/sports_feed_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class FollowedEntitiesPage extends ConsumerWidget {
  const FollowedEntitiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followsAsync = ref.watch(followNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Followed Entities')),
      ),
      body: followsAsync.when(
        data: (follows) {
          if (follows.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_border_rounded,
                      size: 64, color: Colors.grey),
                  AppSpacing.gapMd,
                  Text(context.tr('No Followed Entities'), style: AppTypography.h2),
                  AppSpacing.gapXs,
                  Text(
                    context.tr('Follow sports, matches, teams, or coaches to get personalized alerts.'),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: follows.length,
            itemBuilder: (context, index) {
              final item = follows[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: const Icon(Icons.star_rounded,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    '${item.entityType.toUpperCase()}: ${item.entityId}',
                    style: AppTypography.h3,
                  ),
                  subtitle: Text(
                    context.tr('Followed since {substring}', {'substring': '${item.createdAt.toString().substring(0, 10)}'}),
                    style: AppTypography.caption,
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      ref.read(followNotifierProvider.notifier).toggleFollow(
                            entityType: item.entityType,
                            entityId: item.entityId,
                          );
                    },
                    child: Text(context.tr('Unfollow'),
                        style: TextStyle(color: AppColors.error)),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading follows: {err}', {'err': '$err'}))),
      ),
    );
  }
}
