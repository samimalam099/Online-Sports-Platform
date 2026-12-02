import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/recommendation_feedback.dart';
import '../../domain/entities/recommendation_score.dart';
import '../providers/recommendation_providers.dart';

class RecommendationCardWidget extends ConsumerWidget {
  final RecommendationScore item;
  final VoidCallback? onTap;

  const RecommendationCardWidget({
    super.key,
    required this.item,
    this.onTap,
  });

  Color _getBadgeColor(RecommendationItemType type) {
    switch (type) {
      case RecommendationItemType.academy:
        return AppColors.primary;
      case RecommendationItemType.coach:
        return AppColors.accent;
      case RecommendationItemType.ground:
        return AppColors.secondary;
      case RecommendationItemType.tournament:
        return AppColors.warning;
      case RecommendationItemType.match:
        return AppColors.error;
      case RecommendationItemType.product:
        return Colors.orange;
      case RecommendationItemType.content:
      case RecommendationItemType.video:
        return Colors.teal;
    }
  }

  IconData _getTypeIcon(RecommendationItemType type) {
    switch (type) {
      case RecommendationItemType.academy:
        return Icons.school_rounded;
      case RecommendationItemType.coach:
        return Icons.person_rounded;
      case RecommendationItemType.ground:
        return Icons.stadium_rounded;
      case RecommendationItemType.tournament:
        return Icons.emoji_events_rounded;
      case RecommendationItemType.match:
        return Icons.sports_soccer_rounded;
      case RecommendationItemType.product:
        return Icons.shopping_bag_rounded;
      case RecommendationItemType.content:
      case RecommendationItemType.video:
        return Icons.video_library_rounded;
    }
  }

  void _showFeedbackOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: AppSpacing.insetAllMd,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ctx.tr('Recommendation Controls'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                AppSpacing.gapSm,
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.thumb_up_alt_rounded,
                      color: AppColors.primary),
                  title: Text(ctx.tr('Show More Like This')),
                  onTap: () {
                    ref.read(recommendationEngineProvider).submitFeedback(
                          RecommendationFeedback(
                            id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
                            userId: 'user_a',
                            itemId: item.itemId,
                            itemType: item.itemType,
                            feedbackType: RecommendationFeedbackType.showMore,
                            createdAt: DateTime.now(),
                          ),
                        );
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.thumb_down_alt_rounded,
                      color: AppColors.warning),
                  title: Text(ctx.tr('Show Less Like This')),
                  onTap: () {
                    ref.read(recommendationEngineProvider).submitFeedback(
                          RecommendationFeedback(
                            id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
                            userId: 'user_a',
                            itemId: item.itemId,
                            itemType: item.itemType,
                            feedbackType: RecommendationFeedbackType.showLess,
                            createdAt: DateTime.now(),
                          ),
                        );
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility_off_rounded,
                      color: AppColors.error),
                  title: Text(ctx.tr('Not Interested / Hide Item')),
                  onTap: () {
                    ref
                        .read(recommendationEngineProvider)
                        .hideRecommendation('user_a', item.itemId);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded,
                      color: AppColors.secondary),
                  title: Text(ctx.tr('Why am I seeing this?')),
                  subtitle: Text(item.explanation),
                  onTap: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final matchPercent = (item.finalScore * 100).round();
    final badgeColor = _getBadgeColor(item.itemType);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(_getTypeIcon(item.itemType),
                    size: 16, color: badgeColor),
                label: Text(
                  context.tr(item.itemType.displayName),
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                backgroundColor: badgeColor.withAlpha(20),
                side: BorderSide.none,
              ),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      context.tr('{percent}% Match', {'percent': '$matchPercent'}),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    onPressed: () => _showFeedbackOptions(context, ref),
                  ),
                ],
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            item.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          AppSpacing.gapXs,
          Text(
            item.subtitle,
            style: theme.textTheme.bodyMedium,
          ),
          AppSpacing.gapSm,
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 15, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                context.tr('Jaipur • 2.4 km away'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => context.push(AppRoutes.venueMap),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.map_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        context.tr('Map'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 14, color: AppColors.primary),
              AppSpacing.gapXs,
              Expanded(
                child: Text(
                  item.explanation,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.darkTextMuted,
                    fontStyle: FontStyle.italic,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
