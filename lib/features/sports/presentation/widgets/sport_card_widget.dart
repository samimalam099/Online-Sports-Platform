import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';
import '../utils/sport_image_resolver.dart';

class SportCardWidget extends StatelessWidget {
  final SportEntity sport;
  final bool isCompact;
  final bool isGrid;

  const SportCardWidget({
    super.key,
    required this.sport,
    this.isCompact = false,
    this.isGrid = false,
  });

  IconData _getIconData(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'sports_cricket_rounded':
      case 'cricket-ball':
      case 'cricket':
        return Icons.sports_cricket_rounded;
      case 'sports_soccer_rounded':
      case 'soccer-ball':
      case 'football':
        return Icons.sports_soccer_rounded;
      case 'sports_tennis_rounded':
      case 'tennis-racket':
      case 'tennis':
      case 'padel':
      case 'pickleball':
        return Icons.sports_tennis_rounded;
      case 'shuttlecock':
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'sports_basketball_rounded':
      case 'basketball':
        return Icons.sports_basketball_rounded;
      case 'sports_volleyball_rounded':
      case 'volleyball':
        return Icons.sports_volleyball_rounded;
      case 'pool_rounded':
      case 'swimming':
        return Icons.pool_rounded;
      case 'sports_kabaddi_rounded':
      case 'kabaddi':
      case 'wrestling':
        return Icons.sports_kabaddi_rounded;
      case 'directions_run_rounded':
      case 'directions_run':
      case 'running':
      case 'athletics':
      case 'kho-kho':
      case 'kho_kho':
        return Icons.directions_run_rounded;
      case 'sports_hockey_rounded':
      case 'hockey-stick':
      case 'hockey':
        return Icons.sports_hockey_rounded;
      case 'sports_handball_rounded':
      case 'handball':
      case 'squash':
        return Icons.sports_handball_rounded;
      case 'table-tennis':
        return Icons.table_restaurant_rounded;
      case 'boxing':
        return Icons.sports_mma_rounded;
      case 'mma':
        return Icons.sports_martial_arts_rounded;
      case 'chess':
      case 'games_rounded':
        return Icons.extension_rounded;
      case 'cycling':
        return Icons.directions_bike_rounded;
      case 'skating':
        return Icons.skateboarding_rounded;
      case 'archery':
      case 'shooting':
        return Icons.adjust_rounded;
      case 'snooker':
        return Icons.sports_baseball_rounded;
      case 'golf':
        return Icons.golf_course_rounded;
      case 'gymnastics':
      case 'yoga':
        return Icons.self_improvement_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      case 'esports':
        return Icons.sports_esports_rounded;
      default:
        return Icons.sports_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconData = _getIconData(sport.iconName);
    final highlightBadge = SportImageResolver.getSportHighlightBadge(sport.slug);

    // 1. Compact Carousel View
    if (isCompact) {
      return SizedBox(
        width: 140,
        child: AppCard(
          padding: EdgeInsets.zero,
          onTap: () => context.push('/sports/${sport.slug}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  height: 76,
                  width: double.infinity,
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: SportImageResolver.buildSportImage(
                        slugOrName: sport.slug,
                        customUrl: sport.imageUrl,
                        size: 56,
                        fit: BoxFit.contain,
                        fallback: Icon(iconData, size: 28, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(sport.name),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sport.categories.map((c) => context.tr(c.displayName)).take(1).join(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 2. Grid Card View
    if (isGrid) {
      return AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push('/sports/${sport.slug}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SportImageResolver.buildSportImage(
                          slugOrName: sport.slug,
                          customUrl: sport.imageUrl,
                          size: 78,
                          fit: BoxFit.contain,
                          fallback: Icon(iconData, size: 36, color: AppColors.primary),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.black.withOpacity(0.6)
                              : Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(iconData, size: 12, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              sport.categories.map((c) => context.tr(c.displayName)).take(1).join(),
                              style: TextStyle(
                                fontSize: 9,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (sport.isPopular)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_fire_department_rounded, size: 12, color: Colors.white),
                              const SizedBox(width: 2),
                              Text(
                                context.tr('HOT'),
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(sport.name),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(sport.description),
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          context.tr(highlightBadge),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 3. Main List View (Ultra-Elevated Dynamic Sports Card)
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/sports/${sport.slug}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 3D Sport Equipment Thumbnail (matching 2nd logo style)
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: SportImageResolver.buildSportImage(
                      slugOrName: sport.slug,
                      customUrl: sport.imageUrl,
                      size: 70,
                      fit: BoxFit.contain,
                      fallback: Icon(iconData, size: 36, color: AppColors.primary),
                    ),
                  ),
                ),
                // Top Floating Icon Badge
                Positioned(
                  top: 5,
                  left: 5,
                  child: Container(
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.12)
                          : Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                    child: Icon(iconData, size: 11, color: AppColors.primary),
                  ),
                ),
                // Bottom Hot Badge Overlay
                if (sport.isPopular)
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded, size: 10, color: Colors.white),
                          const SizedBox(width: 2),
                          Text(
                            context.tr('HOT'),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.gapMd,

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Popularity
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        context.tr(sport.name),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (sport.isPopular) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.warning.withAlpha(80), width: 0.8),
                        ),
                        child: Text(
                          context.tr('TRENDING'),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.warning,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Description
                Text(
                  context.tr(sport.description),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Category badges and feature badge
                Row(
                  children: [
                    Wrap(
                      spacing: 4,
                      children: sport.categories.take(2).map((cat) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            context.tr(cat.displayName),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(highlightBadge),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
