import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/smart_search_bar.dart';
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
    final filteredSportsAsync = ref.watch(filteredSportsProvider);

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

            // All Sports Directory
            Text('Browse All Sports', style: AppTypography.h2),
            const SizedBox(height: 12),
            filteredSportsAsync.when(
              data: (sports) {
                if (sports.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No sports found')),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sports.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => SportCardWidget(sport: sports[i]),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 36),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => ref.refresh(allSportsProvider),
                        child: const Text('Tap to refresh sports'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
