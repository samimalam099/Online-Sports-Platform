import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../sports/domain/entities/sport_category.dart';
import '../../../sports/presentation/providers/recent_searches_provider.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/location_header_widget.dart';
import '../../../sports/presentation/widgets/quick_action_card_widget.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../../../sports/presentation/widgets/section_header_widget.dart';
import '../../../sports/presentation/widgets/sport_card_widget.dart';
import '../../../sports/presentation/widgets/sport_chip_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final popularSportsAsync = ref.watch(popularSportsProvider);
    final recommendedSportsAsync = ref.watch(recommendedSportsProvider);
    final filteredSportsAsync = ref.watch(filteredSportsProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final query = ref.watch(sportSearchQueryProvider);

    final preferredSports = user?.playerProfile?.preferredSports ?? [];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Location Header
              const LocationHeaderWidget(),
              AppSpacing.gapMd,

              // Prominent Search Bar
              SearchBarWidget(
                onSubmitted: (val) {
                  context.push(AppRoutes.sports);
                },
              ),
              AppSpacing.gapLg,

              // If user is searching actively on home screen
              if (query.isNotEmpty) ...[
                SectionHeaderWidget(
                  title: 'Search Results for "$query"',
                  actionText: 'Clear',
                  onAction: () =>
                      ref.read(sportSearchQueryProvider.notifier).state = '',
                ),
                AppSpacing.gapMd,
                filteredSportsAsync.when(
                  data: (sports) {
                    if (sports.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: AppSpacing.insetAllLg,
                          child: Text('No sports found matching "$query"',
                              style: theme.textTheme.bodyMedium),
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sports.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          SportCardWidget(sport: sports[i]),
                    );
                  },
                  loading: () =>
                      const AppLoading(message: 'Searching sports...'),
                  error: (err, _) => AppErrorView(message: err.toString()),
                ),
              ] else ...[
                // "Your Sports" Personalization Section
                SectionHeaderWidget(
                  title: 'Your Sports',
                  actionText:
                      preferredSports.isNotEmpty ? 'Edit' : 'Choose Sports',
                  onAction: () => context.push(AppRoutes.profileSetup),
                ),
                AppSpacing.gapSm,
                if (preferredSports.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: preferredSports.map((sportName) {
                      return ActionChip(
                        avatar: const Icon(Icons.sports_cricket_rounded,
                            size: 18, color: AppColors.primary),
                        label: Text(sportName),
                        backgroundColor: AppColors.primary.withAlpha(25),
                        onPressed: () {
                          final slug =
                              sportName.toLowerCase().replaceAll(' ', '-');
                          context.push('/sports/$slug');
                        },
                      );
                    }).toList(),
                  )
                else
                  AppCard(
                    onTap: () => context.push(AppRoutes.profileSetup),
                    child: Row(
                      children: [
                        const Icon(Icons.sports_rounded,
                            color: AppColors.primary),
                        AppSpacing.gapMd,
                        Expanded(
                          child: Text(
                            'Personalize your home feed by picking your favorite sports.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const Icon(Icons.add_circle_outline_rounded,
                            color: AppColors.primary),
                      ],
                    ),
                  ),

                AppSpacing.gapLg,

                // Quick Action Cards
                Text('Quick Actions',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                AppSpacing.gapSm,
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.5,
                  children: [
                    QuickActionCardWidget(
                      data: QuickActionItemData(
                        title: 'Find a Sport',
                        icon: Icons.sports_basketball_rounded,
                        isPrimary: true,
                        onTap: () => context.push(AppRoutes.sports),
                      ),
                    ),
                    QuickActionCardWidget(
                      data: QuickActionItemData(
                        title: 'Find Academy',
                        icon: Icons.school_rounded,
                        onTap: () => context.push(AppRoutes.academies),
                      ),
                    ),
                    QuickActionCardWidget(
                      data: QuickActionItemData(
                        title: 'Find Ground',
                        icon: Icons.stadium_rounded,
                        onTap: () => context.push(AppRoutes.grounds),
                      ),
                    ),
                    QuickActionCardWidget(
                      data: QuickActionItemData(
                        title: 'Find Coach',
                        icon: Icons.sports_rounded,
                        onTap: () => context.push(AppRoutes.coaches),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,

                // Recent Searches
                if (recentSearches.isNotEmpty) ...[
                  SectionHeaderWidget(
                    title: 'Recent Searches',
                    actionText: 'Clear All',
                    onAction: () =>
                        ref.read(recentSearchesProvider.notifier).clearAll(),
                  ),
                  AppSpacing.gapSm,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: recentSearches.map((search) {
                      return Chip(
                        label: Text(search),
                        onDeleted: () => ref
                            .read(recentSearchesProvider.notifier)
                            .removeSearch(search),
                        deleteIcon: const Icon(Icons.close_rounded, size: 16),
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapLg,
                ],

                // Popular Sports Carousel
                SectionHeaderWidget(
                  title: 'Popular Sports',
                  actionText: 'See All',
                  onAction: () => context.push(AppRoutes.sports),
                ),
                AppSpacing.gapSm,
                SizedBox(
                  height: 160,
                  child: popularSportsAsync.when(
                    data: (sports) {
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: sports.length,
                        separatorBuilder: (_, __) => AppSpacing.gapSm,
                        itemBuilder: (ctx, i) =>
                            SportCardWidget(sport: sports[i], isCompact: true),
                      );
                    },
                    loading: () => const AppLoading(),
                    error: (err, _) =>
                        Text('Error loading popular sports: $err'),
                  ),
                ),
                AppSpacing.gapLg,

                // Recommended Sports Section
                const SectionHeaderWidget(
                  title: 'Recommended For You',
                ),
                AppSpacing.gapSm,
                recommendedSportsAsync.when(
                  data: (sports) {
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sports.take(3).length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          SportCardWidget(sport: sports[i]),
                    );
                  },
                  loading: () => const AppLoading(),
                  error: (err, _) =>
                      Text('Error loading recommendations: $err'),
                ),
                AppSpacing.gapLg,

                // All Sports with Category Filter Chips
                const SectionHeaderWidget(
                  title: 'Explore All Sports',
                ),
                AppSpacing.gapSm,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: SportCategory.values.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SportChipWidget(
                          category: cat,
                          isSelected: isSelected,
                          onTap: () {
                            ref
                                .read(selectedCategoryFilterProvider.notifier)
                                .state = cat;
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.gapMd,

                filteredSportsAsync.when(
                  data: (sports) {
                    if (sports.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                            child: Text('No sports found in this category.')),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sports.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          SportCardWidget(sport: sports[i]),
                    );
                  },
                  loading: () =>
                      const AppLoading(message: 'Loading sports catalog...'),
                  error: (err, _) => AppErrorView(message: err.toString()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
