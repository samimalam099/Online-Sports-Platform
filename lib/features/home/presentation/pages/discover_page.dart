import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../sports/domain/entities/sport_category.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/sport_card_widget.dart';

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  bool _isGridView = false;
  String _activeTypeFilter = 'all'; // 'all', 'popular', 'team', 'individual', 'racket', 'outdoor', 'indoor'

  final List<Map<String, String>> _typeFilters = const [
    {'id': 'all', 'label': 'All Sports'},
    {'id': 'popular', 'label': 'Trending 🔥'},
    {'id': 'team', 'label': 'Team Sports 👥'},
    {'id': 'individual', 'label': 'Individual 🎯'},
    {'id': 'racket', 'label': 'Racket 🏸'},
    {'id': 'outdoor', 'label': 'Outdoor ☀️'},
    {'id': 'indoor', 'label': 'Indoor 🏢'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allSportsAsync = ref.watch(filteredSportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Discover Sports')),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_rounded),
            tooltip: context.tr('Sports Map'),
            onPressed: () => context.push(AppRoutes.venueMap),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            tooltip: context.tr('buy_product'),
            onPressed: () => context.push(AppRoutes.marketplace),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Universal Search Bar
            SmartSearchBar(
              readOnly: true,
              hintText: context.tr('Discover sports, academies, coaches...'),
              onTap: () => context.push(AppRoutes.search),
            ),
            const SizedBox(height: 14),

            // Secondary Quick Filter Tabs
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _typeFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final filter = _typeFilters[index];
                  final isSelected = _activeTypeFilter == filter['id'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeTypeFilter = filter['id']!;
                      });
                      // Update category provider if needed
                      if (filter['id'] == 'all' || filter['id'] == 'popular') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.all;
                      } else if (filter['id'] == 'team') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.team;
                      } else if (filter['id'] == 'individual') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.individual;
                      } else if (filter['id'] == 'racket') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.racket;
                      } else if (filter['id'] == 'outdoor') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.outdoor;
                      } else if (filter['id'] == 'indoor') {
                        ref.read(selectedCategoryFilterProvider.notifier).state =
                            SportCategory.indoor;
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurfaceVariant),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark ? Colors.white12 : Colors.black12),
                        ),
                      ),
                      child: Text(
                        context.tr(filter['label']!),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Sports Directory Header with View Toggle
            allSportsAsync.when(
              data: (sports) {
                // Secondary client filter for trending
                final displayedSports = _activeTypeFilter == 'popular'
                    ? sports.where((s) => s.isPopular || s.popularityScore > 8.0).toList()
                    : sports;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  context.tr('Browse All Sports'),
                                  style: AppTypography.h2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  context.tr('{count} Available', {'count': '${displayedSports.length}'}),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // View Mode Switcher
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.view_agenda_rounded,
                                  size: 18,
                                  color: !_isGridView
                                      ? AppColors.primary
                                      : (isDark ? Colors.white38 : Colors.black38),
                                ),
                                tooltip: context.tr('List View'),
                                onPressed: () {
                                  setState(() => _isGridView = false);
                                },
                                visualDensity: VisualDensity.compact,
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.grid_view_rounded,
                                  size: 18,
                                  color: _isGridView
                                      ? AppColors.primary
                                      : (isDark ? Colors.white38 : Colors.black38),
                                ),
                                tooltip: context.tr('Grid View'),
                                onPressed: () {
                                  setState(() => _isGridView = true);
                                },
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    if (displayedSports.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(Icons.search_off_rounded,
                                  size: 48, color: Colors.grey),
                              const SizedBox(height: 8),
                              Text(
                                context.tr('No sports found matching your criteria'),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _activeTypeFilter = 'all';
                                  });
                                  ref
                                      .read(sportSearchQueryProvider.notifier)
                                      .state = '';
                                  ref
                                      .read(
                                          selectedCategoryFilterProvider.notifier)
                                      .state = SportCategory.all;
                                },
                                child: Text(context.tr('Reset All Filters')),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_isGridView)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayedSports.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.76,
                        ),
                        itemBuilder: (ctx, i) => SportCardWidget(
                          sport: displayedSports[i],
                          isGrid: true,
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayedSports.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (ctx, i) => SportCardWidget(
                          sport: displayedSports[i],
                          isGrid: false,
                        ),
                      ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(36.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      const Icon(Icons.refresh_rounded,
                          color: AppColors.primary, size: 36),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => ref.refresh(allSportsProvider),
                        child: Text(context.tr('Tap to refresh sports directory')),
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
