import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../recommendations/presentation/providers/recommendation_providers.dart';
import '../../../recommendations/presentation/widgets/recommendation_card_widget.dart';
import '../../../sports/domain/entities/sport_category.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/sport_card_widget.dart';

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  String _selectedCategorySlug = 'all';

  final List<Map<String, dynamic>> _categories = const [
    {'id': 'all', 'name': 'All', 'icon': Icons.apps_rounded},
    {'id': 'sports', 'name': 'Sports', 'icon': Icons.sports_cricket_rounded},
    {'id': 'academies', 'name': 'Academies', 'icon': Icons.school_rounded},
    {'id': 'coaches', 'name': 'Coaches', 'icon': Icons.person_rounded},
    {'id': 'grounds', 'name': 'Grounds', 'icon': Icons.stadium_rounded},
    {'id': 'matches', 'name': 'Matches', 'icon': Icons.sports_soccer_rounded},
    {
      'id': 'tournaments',
      'name': 'Tournaments',
      'icon': Icons.emoji_events_rounded
    },
    {'id': 'products', 'name': 'Products', 'icon': Icons.shopping_bag_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final popularSportsAsync = ref.watch(popularSportsProvider);
    final filteredSportsAsync = ref.watch(filteredSportsProvider);
    final personalizedFeedAsync = ref.watch(personalizedHomeFeedProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Sports & Venues'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_rounded),
            tooltip: 'Sports Map',
            onPressed: () => context.push(AppRoutes.venueMap),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            tooltip: 'Buy Product',
            onPressed: () => context.push(AppRoutes.marketplace),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input
            SmartSearchBar(
              hintText: 'Discover sports, venues, coaches, events...',
              onSubmitted: (val) {
                ref.read(sportSearchQueryProvider.notifier).state = val;
                context.push(AppRoutes.sports);
              },
            ),
            const SizedBox(height: 16),

            // Horizontal Category Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategorySlug == cat['id'];
                  return ChoiceChip(
                    avatar: Icon(
                      cat['icon'] as IconData,
                      size: 16,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                    label: Text(cat['name'] as String),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: isDark
                        ? AppColors.darkSurface
                        : AppColors.lightSurfaceVariant,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white : AppColors.darkBackground),
                    ),
                    onSelected: (val) {
                      setState(() {
                        _selectedCategorySlug = cat['id'] as String;
                      });

                      // Direct route navigation for specific categories
                      if (cat['id'] == 'academies') {
                        context.push(AppRoutes.academies);
                      } else if (cat['id'] == 'coaches') {
                        context.push(AppRoutes.coaches);
                      } else if (cat['id'] == 'grounds') {
                        context.push(AppRoutes.grounds);
                      } else if (cat['id'] == 'matches') {
                        context.push(AppRoutes.matches);
                      } else if (cat['id'] == 'tournaments') {
                        context.push(AppRoutes.tournaments);
                      } else if (cat['id'] == 'products') {
                        context.push(AppRoutes.marketplace);
                      }
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Trending Near You Banner
            PremiumCard(
              backgroundColor: AppColors.primary.withAlpha(20),
              borderColor: AppColors.primary.withAlpha(60),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_fire_department_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Trending Near You',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          'Night Cricket Matches & Indoor Badminton Courts in Jaipur',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recommended For You
            Text('Recommended For You', style: AppTypography.h2),
            const SizedBox(height: 12),
            personalizedFeedAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return const Text('No recommendations available.');
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.take(2).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) =>
                      RecommendationCardWidget(item: items[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            const SizedBox(height: 24),

            // Popular Sports Grid
            Text('Popular Sports', style: AppTypography.h2),
            const SizedBox(height: 12),
            popularSportsAsync.when(
              data: (sports) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.6,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: sports.length,
                  itemBuilder: (ctx, i) =>
                      SportCardWidget(sport: sports[i], isCompact: true),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            const SizedBox(height: 24),

            // All Sports Directory
            Text('Browse All Sports', style: AppTypography.h2),
            const SizedBox(height: 12),
            filteredSportsAsync.when(
              data: (sports) {
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sports.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => SportCardWidget(sport: sports[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
