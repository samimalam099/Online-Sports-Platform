import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../grounds/presentation/widgets/ground_card.dart';
import '../../../sports/domain/entities/sport_category.dart';
import '../../../sports/domain/entities/sport_entity.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/location_selector_sheet.dart';
import '../../../sports/presentation/widgets/sport_card_widget.dart';

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  String _selectedCategorySlug = 'all';
  String _searchQuery = '';
  SportCategory? _selectedSportCategory;
  bool _isGridView = false;

  final List<Map<String, dynamic>> _categories = const [
    {'id': 'all', 'name': 'All', 'icon': Icons.explore_rounded},
    {'id': 'sports', 'name': 'Sports', 'icon': Icons.sports_cricket_rounded},
    {'id': 'grounds', 'name': 'Venues & Turfs', 'icon': Icons.stadium_rounded},
    {'id': 'academies', 'name': 'Academies', 'icon': Icons.school_rounded},
    {'id': 'coaches', 'name': 'Coaches', 'icon': Icons.person_rounded},
    {'id': 'matches', 'name': 'Matches', 'icon': Icons.sports_soccer_rounded},
    {'id': 'tournaments', 'name': 'Tournaments', 'icon': Icons.emoji_events_rounded},
    {'id': 'products', 'name': 'Buy Gear', 'icon': Icons.shopping_bag_rounded},
  ];

  void _showLocationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocationSelectorSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allSportsAsync = ref.watch(allSportsProvider);
    final venuesAsync = ref.watch(venuesListProvider);
    final locationAsync = ref.watch(locationProvider);

    final currentLocationName = locationAsync.when(
      data: (loc) => '${loc.city}, ${loc.state}',
      loading: () => 'Detecting location...',
      error: (_, __) => 'Jaipur, Rajasthan',
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discover Sports & Venues',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            InkWell(
              onTap: _showLocationSheet,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_rounded, size: 13, color: AppColors.primary),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      currentLocationName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(isDark ? 40 : 20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.map_rounded, size: 20, color: AppColors.primary),
            ),
            tooltip: 'Interactive Sports Map',
            onPressed: () => context.push(AppRoutes.venueMap),
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shopping_bag_outlined, size: 20, color: AppColors.primary),
            ),
            tooltip: 'Sports Marketplace',
            onPressed: () => context.push(AppRoutes.marketplace),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allSportsProvider);
          ref.invalidate(venuesListProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.insetAllLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Search Bar with Live Filter
              SmartSearchBar(
                hintText: 'Search sports, turfs, academies, coaches...',
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
                onSubmitted: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
              ),
              const SizedBox(height: 16),

              // 2. Horizontal Category Pills
              SizedBox(
                height: 42,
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
                        fontSize: 12.5,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white : AppColors.darkBackground),
                      ),
                      onSelected: (val) {
                        final catId = cat['id'] as String;
                        if (catId == 'academies') {
                          context.push(AppRoutes.academies);
                        } else if (catId == 'coaches') {
                          context.push(AppRoutes.coaches);
                        } else if (catId == 'matches') {
                          context.push(AppRoutes.matches);
                        } else if (catId == 'tournaments') {
                          context.push(AppRoutes.tournaments);
                        } else if (catId == 'products') {
                          context.push(AppRoutes.marketplace);
                        } else {
                          setState(() {
                            _selectedCategorySlug = catId;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 3. Render content based on selected filter
              if (_selectedCategorySlug == 'all') ...[
                // Trending Sports Carousel
                _buildTrendingSportsSection(allSportsAsync, isDark),
                const SizedBox(height: 24),

                // Top Bookable Venues Nearby
                _buildFeaturedVenuesSection(venuesAsync, isDark),
                const SizedBox(height: 24),

                // All Sports Catalog
                _buildSportsCatalogSection(allSportsAsync, isDark),
              ] else if (_selectedCategorySlug == 'sports') ...[
                _buildSportsCatalogSection(allSportsAsync, isDark),
              ] else if (_selectedCategorySlug == 'grounds') ...[
                _buildFullVenuesSection(venuesAsync, isDark),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- SECTION: TRENDING SPORTS ---
  Widget _buildTrendingSportsSection(AsyncValue<List<SportEntity>> sportsAsync, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, color: AppColors.warning, size: 22),
                const SizedBox(width: 6),
                Text('Popular & Trending Sports', style: AppTypography.h2),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _selectedCategorySlug = 'sports'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        sportsAsync.when(
          data: (sports) {
            // Pick popular sports, or fallback to first 6 sports
            final trending = sports.where((s) => s.isPopular).isNotEmpty
                ? sports.where((s) => s.isPopular).toList()
                : sports.take(6).toList();

            return SizedBox(
              height: 136,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trending.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => SportCardWidget(sport: trending[i], isCompact: true),
              ),
            );
          },
          loading: () => const SizedBox(
            height: 136,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  // --- SECTION: FEATURED VENUES NEARBY ---
  Widget _buildFeaturedVenuesSection(AsyncValue<List<dynamic>> venuesAsync, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.stadium_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: 6),
                Text('Bookable Venues & Turfs', style: AppTypography.h2),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _selectedCategorySlug = 'grounds'),
              child: const Text('See All Grounds'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        venuesAsync.when(
          data: (venues) {
            if (venues.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('No grounds currently registered in this city.'),
                    ),
                  ],
                ),
              );
            }

            final featured = venues.take(3).toList();
            return Column(
              children: featured.map((venue) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GroundCard(
                    venue: venue,
                    onTap: () => context.push('/grounds/${venue.id}'),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  // --- SECTION: ALL SPORTS CATALOG ---
  Widget _buildSportsCatalogSection(AsyncValue<List<SportEntity>> sportsAsync, bool isDark) {
    return sportsAsync.when(
      data: (sports) {
        // Filter sports by search query and category pill
        final filtered = sports.where((s) {
          final matchesQuery = _searchQuery.isEmpty ||
              s.name.toLowerCase().contains(_searchQuery) ||
              s.description.toLowerCase().contains(_searchQuery) ||
              s.slug.toLowerCase().contains(_searchQuery);

          final matchesCat = _selectedSportCategory == null ||
              s.categories.contains(_selectedSportCategory);

          return matchesQuery && matchesCat;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Count & Grid/List Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Browse All Sports (${filtered.length})',
                  style: AppTypography.h2,
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.view_list_rounded,
                        color: !_isGridView ? AppColors.primary : Colors.grey,
                      ),
                      tooltip: 'List View',
                      onPressed: () => setState(() => _isGridView = false),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.grid_view_rounded,
                        color: _isGridView ? AppColors.primary : Colors.grey,
                      ),
                      tooltip: 'Grid View',
                      onPressed: () => setState(() => _isGridView = true),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Secondary Category Filters (Team, Racket, Indoor, Outdoor, Individual)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All Disciplines'),
                    selected: _selectedSportCategory == null,
                    selectedColor: AppColors.primary.withAlpha(30),
                    onSelected: (_) {
                      setState(() => _selectedSportCategory = null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...SportCategory.values.map((cat) {
                    final isSel = _selectedSportCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat.displayName),
                        selected: isSel,
                        selectedColor: AppColors.primary.withAlpha(30),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSel ? AppColors.primary : null,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedSportCategory = isSel ? null : cat;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Sports Content
            if (filtered.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        'No sports found matching "$_searchQuery"',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedSportCategory = null;
                          });
                        },
                        child: const Text('Clear search & filters'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (_isGridView) ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (ctx, i) => SportCardWidget(sport: filtered[i], isGrid: true),
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (ctx, i) => SportCardWidget(sport: filtered[i]),
              ),
            ],
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 36),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.refresh(allSportsProvider),
                child: const Text('Tap to retry loading sports'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- SECTION: FULL GROUNDS DIRECTORY ---
  Widget _buildFullVenuesSection(AsyncValue<List<dynamic>> venuesAsync, bool isDark) {
    return venuesAsync.when(
      data: (venues) {
        final filteredVenues = venues.where((v) {
          if (_searchQuery.isEmpty) return true;
          final q = _searchQuery.toLowerCase();
          final name = (v.name ?? '').toString().toLowerCase();
          final city = (v.city ?? '').toString().toLowerCase();
          final sports = (v.sports as List<dynamic>?)?.map((s) => s.toString().toLowerCase()).join(' ') ?? '';
          return name.contains(q) || city.contains(q) || sports.contains(q);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sports Venues & Turfs (${filteredVenues.length})', style: AppTypography.h2),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.venueMap),
                  icon: const Icon(Icons.map_rounded, size: 16),
                  label: const Text('Map View'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filteredVenues.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.stadium_outlined, size: 54, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text(
                        'No venues found for your search',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => setState(() => _searchQuery = ''),
                        child: const Text('Clear Search'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredVenues.length,
                itemBuilder: (ctx, i) {
                  final v = filteredVenues[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GroundCard(
                      venue: v,
                      onTap: () => context.push('/grounds/${v.id}'),
                    ),
                  );
                },
              ),
            ],
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, _) => Center(
        child: Text('Error loading venues: $err'),
      ),
    );
  }
}
