import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../sports/domain/entities/sport_category.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/sport_card_widget.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../grounds/presentation/widgets/ground_card.dart';

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  String _selectedCategorySlug = 'all';
  bool _isGridView = false;
  String _activeTypeFilter = 'all'; // 'all', 'popular', 'team', 'individual', 'racket', 'outdoor', 'indoor'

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
    final venuesAsync = ref.watch(venuesListProvider);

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
            // Smart Search Bar with Real-time Filtering
            SmartSearchBar(
              hintText: 'Discover sports, venues, coaches, events...',
              onChanged: (val) {
                ref.read(sportSearchQueryProvider.notifier).state = val;
              },
              onSubmitted: (val) {
                ref.read(sportSearchQueryProvider.notifier).state = val;
                if (val.trim().isNotEmpty) {
                  context.push(AppRoutes.sports);
                }
              },
            ),
            const SizedBox(height: 14),

            // Horizontal Module Navigation Chips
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
            const SizedBox(height: 16),

            // Hero Feature Banner
            if (_selectedCategorySlug == 'all') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            AppColors.primary.withOpacity(0.25),
                            const Color(0xFF1E293B),
                          ]
                        : [
                            AppColors.primary.withOpacity(0.12),
                            Colors.white,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.sports_soccer_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '32+ Sports Disciplines',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'LIVE BOOKING',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Find Grounds, Academies & Sparring Matches',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Explore high-resolution sports facilities with verified slot timings, coaching batches, and real player communities.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.stadium_rounded,
                              size: 14, color: AppColors.primary),
                          label: const Text('Book Grounds',
                              style: TextStyle(fontSize: 11)),
                          onPressed: () => context.push(AppRoutes.grounds),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.school_rounded,
                              size: 14, color: AppColors.primary),
                          label: const Text('Top Academies',
                              style: TextStyle(fontSize: 11)),
                          onPressed: () => context.push(AppRoutes.academies),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.map_rounded,
                              size: 14, color: AppColors.primary),
                          label: const Text('Explore Map',
                              style: TextStyle(fontSize: 11)),
                          onPressed: () => context.push(AppRoutes.venueMap),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Featured Sports Venues & Turfs Carousel
              venuesAsync.when(
                data: (venues) {
                  if (venues.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text('Featured Sports Venues', style: AppTypography.h2),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${venues.length} Available',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.grounds),
                            child: const Text('View All',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 195,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: venues.take(6).length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final v = venues[i];
                            final imgUrl = v.coverImage.isNotEmpty &&
                                    !v.coverImage.contains('placeholder')
                                ? v.coverImage
                                : (v.gallery.isNotEmpty &&
                                        !v.gallery.first.contains('placeholder')
                                    ? v.gallery.first
                                    : 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80');
                            final priceText = v.startingPriceInPaise > 0
                                ? '₹${(v.startingPriceInPaise / 100).toStringAsFixed(0)}/hr'
                                : 'Slot Booking';
                            return SizedBox(
                              width: 220,
                              child: AppCard(
                                padding: EdgeInsets.zero,
                                onTap: () => context.push('/grounds/${v.id}'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(12)),
                                      child: Stack(
                                        children: [
                                          Image.network(
                                            imgUrl,
                                            height: 105,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                              height: 105,
                                              color: AppColors.primary.withAlpha(30),
                                              child: const Center(
                                                child: Icon(
                                                    Icons.stadium_rounded,
                                                    size: 36,
                                                    color: AppColors.primary),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withOpacity(0.65),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                      Icons.star_rounded,
                                                      size: 12,
                                                      color: Colors.amber),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    v.rating.toStringAsFixed(1),
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 6,
                                            left: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                priceText,
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                    color: Colors.white),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            v.name,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              const Icon(
                                                  Icons.location_on_outlined,
                                                  size: 11,
                                                  color: Colors.grey),
                                              const SizedBox(width: 2),
                                              Expanded(
                                                child: Text(
                                                  '${v.city}${v.sports.isNotEmpty ? " • ${v.sports.first}" : ""}',
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                          fontSize: 10,
                                                          color: Colors.grey),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],

            if (_selectedCategorySlug == 'grounds') ...[
              venuesAsync.when(
                data: (venues) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sports Venues & Turfs', style: AppTypography.h2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${venues.length} Venues',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (venues.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Text('No venues found matching your criteria'),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: venues.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (ctx, i) => GroundCard(
                          venue: venues[i],
                          onTap: () => context.push('/grounds/${venues[i].id}'),
                        ),
                      ),
                  ],
                ),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(36.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text('Failed to load venues: $err'),
                  ),
                ),
              ),
            ],

            if (_selectedCategorySlug != 'grounds') ...[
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
                        filter['label']!,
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
                        Row(
                          children: [
                            Text('Browse All Sports', style: AppTypography.h2),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${displayedSports.length} Available',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                                tooltip: 'List View',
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
                                tooltip: 'Grid View',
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
                              const Text(
                                'No sports found matching your criteria',
                                style: TextStyle(fontWeight: FontWeight.w600),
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
                                child: const Text('Reset All Filters'),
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
                        child: const Text('Tap to refresh sports directory'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ],
          ],
        ),
      ),
    );
  }
}
