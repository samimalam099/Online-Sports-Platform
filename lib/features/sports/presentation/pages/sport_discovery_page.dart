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
            '${sportId[0].toUpperCase()}${sportId.substring(1)} Discovery'),
      ),
      body: SafeArea(
        child: allSportsAsync.when(
          data: (sports) {
            final normId = sportId.toLowerCase().replaceAll('-', '_');
            final sport = sports.firstWhere(
              (s) => s.id == normId || s.slug == sportId.toLowerCase(),
              orElse: () => sports.first,
            );

            return SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sport Header Card
                  AppCard(
                    backgroundColor: AppColors.primary.withAlpha(25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: AppSpacing.insetAllMd,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.sports_rounded,
                                size: 36,
                                color: AppColors.darkBackground,
                              ),
                            ),
                            AppSpacing.gapMd,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sport.name,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 4,
                                    children: sport.categories.map((c) {
                                      return Chip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(c.displayName,
                                            style:
                                                const TextStyle(fontSize: 10)),
                                        backgroundColor:
                                            AppColors.primary.withAlpha(30),
                                        side: BorderSide.none,
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.gapMd,
                        Text(
                          'Discover ${sport.name.toLowerCase()} academies, grounds, coaches, matches and tournaments near you.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  Text(
                    'Explore ${sport.name} Ecosystem',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppSpacing.gapMd,

                  // 1. Academies Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.school_rounded,
                    title: '${sport.name} Academies',
                    subtitle:
                        'Find top-rated ${sport.name.toLowerCase()} academies & training batches near you.',
                    buttonText: 'Explore Academies',
                    onTap: () => context.push(AppRoutes.academies),
                  ),
                  AppSpacing.gapMd,

                  // 2. Grounds Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.stadium_rounded,
                    title: '${sport.name} Grounds & Courts',
                    subtitle:
                        'Book indoor & outdoor ${sport.name.toLowerCase()} courts, turfs and practice nets.',
                    buttonText: 'Explore Grounds',
                    onTap: () => context.push(AppRoutes.grounds),
                  ),
                  AppSpacing.gapMd,

                  // 3. Coaches Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.sports_rounded,
                    title: '${sport.name} Coaches',
                    subtitle:
                        'Hire verified ${sport.name.toLowerCase()} personal coaches and trainers.',
                    buttonText: 'Find Coaches',
                    onTap: () => context.push(AppRoutes.coaches),
                  ),
                  AppSpacing.gapMd,

                  // 4. Local Matches Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.groups_rounded,
                    title: 'Local Matches',
                    subtitle:
                        'Discover & join local pickup ${sport.name.toLowerCase()} matches in your city.',
                    buttonText: 'Find Matches',
                    onTap: () => context.push(AppRoutes.matches),
                  ),
                  AppSpacing.gapMd,

                  // 5. Tournaments Section
                  _buildDiscoveryCard(
                    context,
                    icon: Icons.emoji_events_rounded,
                    title: '${sport.name} Tournaments',
                    subtitle:
                        'Participate in local & national ${sport.name.toLowerCase()} tournaments.',
                    buttonText: 'Explore Tournaments',
                    onTap: () => context.push(AppRoutes.tournaments),
                  ),
                ],
              ),
            );
          },
          loading: () => const AppLoading(message: 'Loading sport details...'),
          error: (err, _) => Center(child: Text('Error: $err')),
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
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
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
