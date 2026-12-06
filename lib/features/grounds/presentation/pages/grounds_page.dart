import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/domain/entities/sport_entity.dart';
import '../../../sports_places/presentation/pages/map_discovery_page.dart';
import '../../../sports_places/presentation/providers/sports_place_providers.dart';
import '../../../sports_places/presentation/widgets/map_filter_bar.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/venue_filter.dart';
import '../providers/ground_providers.dart';
import '../widgets/ground_card.dart';
import '../widgets/ground_filter_sheet.dart';
import 'package:sports_platform/features/sports/presentation/widgets/location_selector_sheet.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';

class GroundsPage extends ConsumerStatefulWidget {
  const GroundsPage({super.key});

  @override
  ConsumerState<GroundsPage> createState() => _GroundsPageState();
}

class _GroundsPageState extends ConsumerState<GroundsPage> {
  final TextEditingController _searchController = TextEditingController();

  static const Map<String, ({String label, String icon, String imageUrl})>
      _sportMetadata = {
    'all': (
      label: 'All Grounds',
      icon: '🏆',
      imageUrl: '/public/sports/custom_game.png',
    ),
    'box-cricket': (
      label: 'Box Cricket Turf',
      icon: '🥅',
      imageUrl: '/public/sports/box_cricket.png',
    ),
    'leather-cricket': (
      label: 'Leather Cricket Ground',
      icon: '🏏',
      imageUrl: '/public/sports/cricket.png',
    ),
    'tennis-cricket': (
      label: 'Tennis Cricket Ground',
      icon: '🎾',
      imageUrl: '/public/sports/cricket.png',
    ),
    'cricket': (
      label: 'Cricket Ground',
      icon: '🏏',
      imageUrl: '/public/sports/cricket.png',
    ),
    'football': (
      label: 'Football Turf',
      icon: '⚽',
      imageUrl: '/public/sports/football.png',
    ),
    'badminton': (
      label: 'Badminton Court',
      icon: '🏸',
      imageUrl: '/public/sports/badminton.png',
    ),
    'tennis': (
      label: 'Tennis Court',
      icon: '🎾',
      imageUrl: '/public/sports/tennis.png',
    ),
    'basketball': (
      label: 'Basketball Court',
      icon: '🏀',
      imageUrl: '/public/sports/basketball.png',
    ),
    'kabaddi': (
      label: 'Kabaddi Ground',
      icon: '🤼',
      imageUrl: '/public/sports/kabaddi.png',
    ),
    'kho-kho': (
      label: 'Kho-Kho Ground',
      icon: '🏃',
      imageUrl: '/public/sports/kho_kho.png',
    ),
    'volleyball': (
      label: 'Volleyball Court',
      icon: '🏐',
      imageUrl: '/public/sports/volleyball.png',
    ),
    'swimming': (
      label: 'Swimming Pool',
      icon: '🏊',
      imageUrl: '/public/sports/swimming.png',
    ),
    'table-tennis': (
      label: 'Table Tennis Court',
      icon: '🏓',
      imageUrl: '/public/sports/table_tennis.png',
    ),
    'pickleball': (
      label: 'Pickleball Court',
      icon: '🏓',
      imageUrl: '/public/sports/pickleball.png',
    ),
    'squash': (
      label: 'Squash Court',
      icon: '🧱',
      imageUrl: '/public/sports/squash.png',
    ),
    'hockey': (
      label: 'Hockey Ground',
      icon: '🏑',
      imageUrl: '/public/sports/hockey.png',
    ),
    'athletics': (
      label: 'Athletics Track',
      icon: '🏃',
      imageUrl: '/public/sports/athletics.png',
    ),
    'padel': (
      label: 'Padel Court',
      icon: '🎾',
      imageUrl: '/public/sports/padel.png',
    ),
    'snooker': (
      label: 'Snooker & Pool',
      icon: '🎱',
      imageUrl: '/public/sports/billiard.png',
    ),
    'skating': (
      label: 'Skating Rink',
      icon: '⛸️',
      imageUrl: '/public/sports/skating.png',
    ),
    'mma': (
      label: 'MMA & Combat',
      icon: '🥊',
      imageUrl: '/public/sports/mma.png',
    ),
    'wrestling': (
      label: 'Wrestling Arena',
      icon: '🤼',
      imageUrl: '/public/sports/wrestling.png',
    ),
    'yoga': (
      label: 'Yoga Studio',
      icon: '🧘',
      imageUrl: '/public/sports/yoga.png',
    ),
    'multi-sport': (
      label: 'Multi-Sport Arena',
      icon: '🏟️',
      imageUrl: '/public/sports/custom_game.png',
    ),
  };

  List<({String id, String label, String icon, String imageUrl})>
      _getCategoryItems(List<SportEntity>? backendSports) {
    final List<({String id, String label, String icon, String imageUrl})>
        items = [];

    // 1. Always 'All Grounds' first
    final allMeta = _sportMetadata['all']!;
    items.add((
      id: 'all',
      label: allMeta.label,
      icon: allMeta.icon,
      imageUrl: allMeta.imageUrl,
    ));

    // 2. Curated prime venue sports
    const priorityKeys = [
      'box-cricket',
      'leather-cricket',
      'tennis-cricket',
      'football',
      'badminton',
      'tennis',
      'basketball',
      'kabaddi',
      'kho-kho',
      'volleyball',
      'swimming',
      'table-tennis',
      'pickleball',
      'squash',
      'hockey',
      'athletics',
      'padel',
      'snooker',
      'skating',
      'mma',
      'multi-sport',
    ];

    for (final key in priorityKeys) {
      final meta = _sportMetadata[key];
      if (meta != null) {
        items.add((
          id: key,
          label: meta.label,
          icon: meta.icon,
          imageUrl: meta.imageUrl,
        ));
      }
    }

    // 3. Dynamically merge any remaining active sports from the backend catalog
    if (backendSports != null && backendSports.isNotEmpty) {
      final existingIds = items.map((e) => e.id.toLowerCase()).toSet();
      for (final sport in backendSports) {
        final slug = sport.slug.toLowerCase();
        if (!existingIds.contains(slug) &&
            !existingIds.contains(sport.name.toLowerCase())) {
          final meta = _sportMetadata[slug];
          final backendImg = (sport.imageUrl != null && sport.imageUrl!.isNotEmpty)
              ? sport.imageUrl!
              : (meta?.imageUrl ?? '/public/sports/${SportImageResolver.getSportFileName(slug)}');
          items.add((
            id: sport.slug,
            label: meta?.label ?? sport.name,
            icon: meta?.icon ?? '🏅',
            imageUrl: backendImg,
          ));
          existingIds.add(slug);
        }
      }
    }

    return items;
  }

  @override
  void initState() {
    super.initState();
    final query = ref.read(venueSearchQueryProvider);
    _searchController.text = query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(venueViewModeProvider);
    final venuesAsync = ref.watch(venuesListProvider);
    final filter = ref.watch(venueFilterProvider);
    final favorites = ref.watch(favoriteVenuesProvider);
    final locationAsync = ref.watch(locationProvider);
    final sportsAsync = ref.watch(allSportsProvider);
    final categories = _getCategoryItems(sportsAsync.asData?.value);

    double? userLat;
    double? userLng;
    String locationText = '📍 ${context.tr('Current Location')}';

    final locData = locationAsync.asData?.value;
    if (locData != null) {
      userLat = locData.latitude;
      userLng = locData.longitude;
      locationText = '📍 ${locData.displayName}';
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: context.tr('Back'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: InkWell(
          onTap: () => LocationSelectorSheet.show(context),
          borderRadius: BorderRadius.circular(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.tr('find_grounds'),
                  style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      locationText,
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down_rounded,
                      size: 18, color: AppColors.primary),
                ],
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            onPressed: () => context.push(AppRoutes.myGroundBookings),
            tooltip: context.tr('my_bookings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter & View Toggle Bar
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    ref.read(venueSearchQueryProvider.notifier).state = val;
                  },
                  decoration: InputDecoration(
                    hintText: context.tr('search_grounds_hint'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(venueSearchQueryProvider.notifier)
                                  .state = '';
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surfaceContainerHigh,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Sports & Games Category Filter Strip
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, index) {
                      final item = categories[index];
                      final currentSports = filter.selectedSportIds;
                      final isSelected = item.id == 'all'
                          ? currentSports.isEmpty
                          : currentSports.contains(item.id);

                      return GestureDetector(
                        onTap: () {
                          List<String> updatedSports = [];

                          if (item.id != 'all') {
                            if (currentSports.length == 1 &&
                                currentSports.contains(item.id)) {
                              updatedSports = [];
                            } else {
                              updatedSports = [item.id];
                            }
                          }

                          ref.read(venueFilterProvider.notifier).state =
                              filter.copyWith(
                            selectedSportIds: updatedSports,
                            sportId: updatedSports.isEmpty
                                ? null
                                : updatedSports.first,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.only(
                            left: 5,
                            right: 12,
                            top: 4,
                            bottom: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primary.withOpacity(0.85),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border.withOpacity(0.4),
                              width: isSelected ? 1.5 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withOpacity(0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 3D Sport Equipment Thumbnail matching Image 2
                              Container(
                                width: 34,
                                height: 34,
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.white.withOpacity(0.9)
                                        : AppColors.border.withOpacity(0.4),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: SportImageResolver.buildSportImage(
                                    slugOrName: item.id,
                                    customUrl: item.imageUrl,
                                    size: 26,
                                    fit: BoxFit.contain,
                                    fallback: Center(
                                      child: Text(
                                        item.icon,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Sport Label
                              Text(
                                context.tr(item.label),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 10,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Filter, Sort & Radius Row
                Row(
                  children: [
                    // Filter Sheet Button
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => GroundFilterSheet(
                              initialFilter: filter,
                              onApply: (newFilter) {
                                ref.read(venueFilterProvider.notifier).state =
                                    newFilter;
                              },
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: filter.hasActiveFilters
                                ? AppColors.primary.withAlpha(20)
                                : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: filter.hasActiveFilters
                                  ? AppColors.primary
                                  : AppColors.lightBorder,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 16,
                                color: filter.hasActiveFilters
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  filter.hasActiveFilters
                                      ? context.tr('Filters ({count})', {'count': '${filter.activeFilterCount}'})
                                      : context.tr('Filters'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: filter.hasActiveFilters
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: filter.hasActiveFilters
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Multi-Choice Sorting Selector Button
                    Consumer(
                      builder: (context, ref, _) {
                        final selectedSorts =
                            ref.watch(venueSortOptionsProvider);
                        final isCustomSort = selectedSorts.isNotEmpty &&
                            !(selectedSorts.length == 1 &&
                                selectedSorts.first ==
                                    VenueSortOption.recommended);

                        String sortLabelText = context.tr('Recommended');
                        if (selectedSorts.isNotEmpty) {
                          if (selectedSorts.length == 1) {
                            sortLabelText = context.tr(selectedSorts.first.label);
                          } else if (selectedSorts
                                  .contains(VenueSortOption.nearest) &&
                              (selectedSorts.contains(
                                      VenueSortOption.highestRated) ||
                                  selectedSorts.contains(
                                      VenueSortOption.recommended))) {
                            sortLabelText = context.tr('Nearest + Top Rated');
                          } else {
                            sortLabelText =
                                '${context.tr(selectedSorts.first.label)} (+${selectedSorts.length - 1})';
                          }
                        }

                        return InkWell(
                          onTap: () => _showMultiSortBottomSheet(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isCustomSort
                                  ? AppColors.primary.withAlpha(20)
                                  : AppColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isCustomSort
                                    ? AppColors.primary
                                    : AppColors.lightBorder,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.swap_vert_rounded,
                                  size: 16,
                                  color: isCustomSort
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    sortLabelText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isCustomSort
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                      color: isCustomSort
                                          ? AppColors.primary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.arrow_drop_down_rounded,
                                  size: 18,
                                  color: isCustomSort
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    // Distance Radius Selector Chip ("10 km")
                    const RadiusSelectorChip(),
                  ],
                ),
              ],
            ),
          ),

          // Main View Content (List or Map)
          Expanded(
            child: viewMode == VenueViewMode.map
                ? const MapDiscoveryPage()
                : venuesAsync.when(
                    data: (venues) {
                      if (venues.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            ref.invalidate(venuesListProvider);
                          },
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: AppSpacing.insetAllLg,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 48),
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.sports_rounded,
                                        size: 40,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    context.tr('No sports grounds found'),
                                    style: AppTypography.h3
                                        .copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24),
                                    child: Text(
                                      context.tr('No grounds matched your active filters or selected sport. Tap below to clear filters and view all verified venues.'),
                                      style: AppTypography.bodySmall
                                          .copyWith(color: AppColors.textSecondary),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(
                                              venueSearchQueryProvider.notifier)
                                          .state = '';
                                      ref
                                          .read(venueFilterProvider.notifier)
                                          .state = const VenueFilter();
                                      ref
                                          .read(
                                              selectedRadiusProvider.notifier)
                                          .state = double.infinity;
                                      ref.invalidate(venuesListProvider);
                                    },
                                    icon: const Icon(Icons.refresh_rounded,
                                        size: 18),
                                    label: Text(
                                        context.tr('Reset Filters & Show All Grounds')),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 24, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      elevation: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(venuesListProvider);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md, 4, AppSpacing.md, 90),
                          itemCount: venues.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                    bottom: 12, left: 4, right: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      venues.length == 1
                                          ? context.tr('{count} Ground Available', {'count': '${venues.length}'})
                                          : context.tr('{count} Grounds Available', {'count': '${venues.length}'}),
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (filter.hasActiveFilters ||
                                        _searchController.text.isNotEmpty)
                                      InkWell(
                                        onTap: () {
                                          _searchController.clear();
                                          ref
                                              .read(venueSearchQueryProvider
                                                  .notifier)
                                              .state = '';
                                          ref
                                              .read(
                                                  venueFilterProvider.notifier)
                                              .state = const VenueFilter();
                                          ref
                                              .read(selectedRadiusProvider
                                                  .notifier)
                                              .state = double.infinity;
                                          ref.invalidate(venuesListProvider);
                                        },
                                        child: Text(
                                          context.tr('Clear Filters'),
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }

                            final venue = venues[index - 1];
                            String? distanceText;
                            if (userLat != null && userLng != null) {
                              final dist =
                                  DistanceCalculator.calculateDistanceInKm(
                                userLat,
                                userLng,
                                venue.latitude,
                                venue.longitude,
                              );
                              distanceText =
                                  DistanceCalculator.formatDistance(dist);
                            }

                            return GroundCard(
                              venue: venue,
                              distanceText: distanceText,
                              isFavorite: favorites.contains(venue.id),
                              onFavoriteToggle: () {
                                ref
                                    .read(favoriteVenuesProvider.notifier)
                                    .toggleFavorite(venue.id);
                              },
                              onTap: () {
                                context.push('/ground/${venue.id}');
                              },
                            );
                          },
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => AppErrorView(
                      message: AppErrorView.friendlyMessage(err),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showMultiSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final selectedSorts = ref.watch(venueSortOptionsProvider);

          return SafeArea(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withAlpha(100),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('Sort & Priority Filters'),
                          style: AppTypography.h3.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ref.read(venueSortOptionsProvider.notifier).state = [
                              VenueSortOption.recommended
                            ];
                          },
                          child: Text(context.tr('Reset')),
                        ),
                      ],
                    ),
                    Text(
                      context.tr('Select multiple options to combine sorting priorities (e.g. Nearest + Top Rated)'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...VenueSortOption.values.map((opt) {
                      final isChecked = selectedSorts.contains(opt);
                      return CheckboxListTile(
                        value: isChecked,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          context.tr(opt.label),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isChecked ? FontWeight.bold : FontWeight.w500,
                            color: isChecked
                                ? AppColors.primary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          context.tr(_getSortSubtitle(opt)),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.lightTextSecondary,
                          ),
                        ),
                        onChanged: (val) {
                          List<VenueSortOption> updated =
                              List.from(selectedSorts);
                          if (val == true) {
                            if (!updated.contains(opt)) updated.add(opt);
                          } else {
                            updated.remove(opt);
                          }
                          if (updated.isEmpty) {
                            updated.add(VenueSortOption.recommended);
                          }
                          ref.read(venueSortOptionsProvider.notifier).state =
                              updated;
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(context.tr('Apply Sorting')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getSortSubtitle(VenueSortOption opt) {
    switch (opt) {
      case VenueSortOption.recommended:
        return 'AI recommended grounds based on popularity';
      case VenueSortOption.nearest:
        return 'Sort by closest distance from your location';
      case VenueSortOption.highestRated:
        return 'Prioritize venues with top customer ratings (4.5+ ★)';
      case VenueSortOption.lowestPrice:
        return 'Show budget-friendly lowest hourly rates first';
      case VenueSortOption.highestPrice:
        return 'Show premium high-end venues first';
      case VenueSortOption.mostAvailable:
        return 'Venues with max available instant booking slots';
    }
  }
}
