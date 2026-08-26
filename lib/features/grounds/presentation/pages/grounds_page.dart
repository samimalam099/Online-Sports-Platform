import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports_places/presentation/pages/map_discovery_page.dart';
import '../../domain/entities/ground_enums.dart';
import '../providers/ground_providers.dart';
import '../widgets/ground_card.dart';
import '../widgets/ground_filter_sheet.dart';

class GroundsPage extends ConsumerStatefulWidget {
  const GroundsPage({super.key});

  @override
  ConsumerState<GroundsPage> createState() => _GroundsPageState();
}

class _GroundsPageState extends ConsumerState<GroundsPage> {
  final TextEditingController _searchController = TextEditingController();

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
    final sortOption = ref.watch(venueSortOptionProvider);
    final favorites = ref.watch(favoriteVenuesProvider);
    final locationAsync = ref.watch(locationProvider);

    double? userLat;
    double? userLng;
    String locationText = '📍 Current Location';

    final locData = locationAsync.asData?.value;
    if (locData != null) {
      userLat = locData.latitude;
      userLng = locData.longitude;
      locationText = '📍 ${locData.displayName}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Find Grounds & Courts',
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            Text(locationText,
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () => context.push(AppRoutes.myGroundBookings),
            tooltip: 'My Bookings',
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
                    hintText: 'Search ground, court or sport',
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
                // Filter, Sort & Map/List Toggle Row
                Row(
                  children: [
                    // Filter Sheet Button
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.filter_list, size: 18),
                        label: Text(
                          filter.hasActiveFilters
                              ? 'Filters (Active)'
                              : 'Filters',
                          style: TextStyle(
                            color: filter.hasActiveFilters
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontWeight: filter.hasActiveFilters
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        onPressed: () {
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
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Sorting Dropdown
                    DropdownButton<VenueSortOption>(
                      value: sortOption,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.sort, size: 20),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(venueSortOptionProvider.notifier).state =
                              val;
                        }
                      },
                      items: VenueSortOption.values.map((opt) {
                        return DropdownMenuItem(
                          value: opt,
                          child:
                              Text(opt.label, style: AppTypography.bodySmall),
                        );
                      }).toList(),
                    ),
                    const SizedBox(width: 8),
                    // Map / List Toggle
                    ToggleButtons(
                      isSelected: [
                        viewMode == VenueViewMode.list,
                        viewMode == VenueViewMode.map,
                      ],
                      onPressed: (index) {
                        ref.read(venueViewModeProvider.notifier).state =
                            index == 0 ? VenueViewMode.list : VenueViewMode.map;
                      },
                      borderRadius: BorderRadius.circular(8),
                      constraints:
                          const BoxConstraints(minWidth: 40, minHeight: 36),
                      children: const [
                        Icon(Icons.view_list, size: 20),
                        Icon(Icons.map, size: 20),
                      ],
                    ),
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
                        return Center(
                          child: Padding(
                            padding: AppSpacing.insetAllLg,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.search_off,
                                    size: 64, color: AppColors.textSecondary),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'No sports grounds found',
                                  style: AppTypography.h3
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Try adjusting your search terms or filter options.',
                                  style: AppTypography.bodySmall
                                      .copyWith(color: AppColors.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(venuesListProvider);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md),
                          itemCount: venues.length,
                          itemBuilder: (context, index) {
                            final venue = venues[index];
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
                    error: (err, stack) => Center(
                      child: Text('Failed to load grounds: $err'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
