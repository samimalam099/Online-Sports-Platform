import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';

class SportCardWidget extends StatelessWidget {
  final SportEntity sport;
  final bool isCompact;

  const SportCardWidget({
    super.key,
    required this.sport,
    this.isCompact = false,
  });

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'sports_cricket_rounded':
        return Icons.sports_cricket_rounded;
      case 'sports_soccer_rounded':
        return Icons.sports_soccer_rounded;
      case 'sports_tennis_rounded':
        return Icons.sports_tennis_rounded;
      case 'sports_basketball_rounded':
        return Icons.sports_basketball_rounded;
      case 'sports_volleyball_rounded':
        return Icons.sports_volleyball_rounded;
      case 'pool_rounded':
        return Icons.pool_rounded;
      case 'sports_kabaddi_rounded':
        return Icons.sports_kabaddi_rounded;
      case 'directions_run_rounded':
        return Icons.directions_run_rounded;
      case 'sports_handball_rounded':
        return Icons.sports_handball_rounded;
      default:
        return Icons.sports_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconData = _getIconData(sport.iconName);

    if (isCompact) {
      return SizedBox(
        width: 140,
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          onTap: () => context.push('/sports/${sport.slug}'),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, size: 28, color: AppColors.primary),
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  sport.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sport.categories.map((c) => c.displayName).take(1).join(),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      onTap: () => context.push('/sports/${sport.slug}'),
      child: Row(
        children: [
          Container(
            padding: AppSpacing.insetAllLg,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, size: 38, color: AppColors.primary),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      sport.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (sport.isPopular) ...[
                      AppSpacing.gapXs,
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.warning,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                AppSpacing.gapXs,
                Text(
                  sport.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.gapSm,
                Wrap(
                  spacing: 4,
                  children: sport.categories.take(2).map((cat) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        cat.displayName,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.darkTextMuted,
          ),
        ],
      ),
    );
  }
}
