import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/sport_category.dart';
import '../providers/sports_providers.dart';
import '../utils/sport_image_resolver.dart';

import '../../../../core/localization/app_localizations.dart';
class SportDiscoveryPage extends ConsumerWidget {
  final String sportId;

  const SportDiscoveryPage({super.key, required this.sportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allSportsAsync = ref.watch(allSportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(
            '{sport} Discovery',
            {'sport': sportId.replaceAll('-', ' ').replaceAll('_', ' ')},
          ),
        ),
      ),
      body: SafeArea(
        child: allSportsAsync.when(
          data: (sports) {
            final normId = sportId.toLowerCase().replaceAll('-', '_');
            final sport = sports.firstWhere(
              (s) => s.id == normId || s.slug == sportId.toLowerCase(),
              orElse: () => sports.first,
            );
            final highlightBadge = SportImageResolver.getSportHighlightBadge(sport.slug);
            final gradientColors = SportImageResolver.getSportGradient(sport.slug);

            return SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sport Hero Image Banner Card
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: Container(
                            height: 180,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: gradientColors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: SportImageResolver.buildSportImage(
                                      slugOrName: sport.slug,
                                      customUrl: sport.imageUrl,
                                      size: 130,
                                      fit: BoxFit.contain,
                                      fallback: const Icon(Icons.sports_rounded, size: 56, color: Colors.white),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.65),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.65),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.stars_rounded, size: 14, color: Colors.amber),
                                      const SizedBox(width: 4),
                                      Text(
                                        context.tr(highlightBadge),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 14,
                                left: 16,
                                right: 16,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr(sport.name),
                                      style: theme.textTheme.headlineMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      children: sport.categories.map((c) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.85),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            context.tr(c.displayName),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Text(
                            sport.description.isNotEmpty
                                ? context.tr(sport.description)
                                : context.tr('Discover {sport} academies, grounds, coaches, matches and tournaments near you.', {'sport': sport.name}),
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  Text(
                    context.tr('Explore {sport} Ecosystem', {'sport': sport.name}),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppSpacing.gapMd,

                  // 1. Academies Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.school_rounded,
                    title: context.tr('{sport} Academies', {'sport': sport.name}),
                    subtitle:
                        context.tr('Find top-rated {sport} academies & training batches near you.', {'sport': sport.name}),
                    buttonText: context.tr('Explore Academies'),
                    onTap: () => context.push(AppRoutes.academies),
                  ),
                  AppSpacing.gapMd,

                  // 2. Grounds Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.stadium_rounded,
                    title: context.tr('{sport} Grounds & Courts', {'sport': sport.name}),
                    subtitle:
                        context.tr('Book indoor & outdoor {sport} courts, turfs and practice nets.', {'sport': sport.name}),
                    buttonText: context.tr('Explore Grounds'),
                    onTap: () => context.push(AppRoutes.grounds),
                  ),
                  AppSpacing.gapMd,

                  // 3. Coaches Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.sports_rounded,
                    title: context.tr('{sport} Coaches', {'sport': sport.name}),
                    subtitle:
                        context.tr('Hire verified {sport} personal coaches and trainers.', {'sport': sport.name}),
                    buttonText: context.tr('Find Coaches'),
                    onTap: () => context.push(AppRoutes.coaches),
                  ),
                  AppSpacing.gapMd,

                  // 4. Local Matches Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.groups_rounded,
                    title: context.tr('Local Matches'),
                    subtitle:
                        context.tr('Discover & join local pickup {sport} matches in your city.', {'sport': sport.name}),
                    buttonText: context.tr('Find Matches'),
                    onTap: () => context.push(AppRoutes.matches),
                  ),
                  AppSpacing.gapMd,

                  // 5. Tournaments Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.emoji_events_rounded,
                    title: context.tr('{sport} Tournaments', {'sport': sport.name}),
                    subtitle:
                        context.tr('Participate in local & national {sport} tournaments.', {'sport': sport.name}),
                    buttonText: context.tr('Explore Tournaments'),
                    onTap: () => context.push(AppRoutes.tournaments),
                  ),
                ],
              ),
            );
          },
          loading: () => AppLoading(message: context.tr('Loading sport details...')),
          error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
        ),
      ),
    );
  }

  Widget _buildDiscoveryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              AppSpacing.gapSm,
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium,
          ),
          AppSpacing.gapMd,
          AppButton(
            text: buttonText,
            variant: AppButtonVariant.outlined,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
