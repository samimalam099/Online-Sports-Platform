import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports_places/presentation/pages/map_discovery_page.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_filter.dart';
import '../providers/coach_providers.dart';
import '../widgets/coach_card.dart';
import '../widgets/coach_filter_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachesPage extends ConsumerStatefulWidget {
  const CoachesPage({super.key});

  @override
  ConsumerState<CoachesPage> createState() => _CoachesPageState();
}

class _CoachesPageState extends ConsumerState<CoachesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final query = ref.read(coachSearchQueryProvider);
    _searchController.text = query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(coachViewModeProvider);
    final coachesAsync = ref.watch(coachesListProvider);
    final sortOption = ref.watch(coachSortOptionProvider);
    final favorites = ref.watch(favoriteCoachesProvider);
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Find a Coach'),
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            Text(locationText, style: AppTypography.caption),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            tooltip: context.tr('My Coach Bookings'),
            onPressed: () => context.push('/coach-bookings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: context.tr('Search coach, sport or skill'),
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(coachSearchQueryProvider.notifier)
                                        .state = '';
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) {
                          ref.read(coachSearchQueryProvider.notifier).state =
                              val;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.tune),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => const CoachFilterSheet(),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),

                // View Mode Toggle & Sorting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Sorting Dropdown
                    DropdownButton<CoachSortOption>(
                      value: sortOption,
                      isDense: true,
                      underline: const SizedBox(),
                      items: CoachSortOption.values.map((opt) {
                        return DropdownMenuItem(
                          value: opt,
                          child: Text(context.tr(opt.label),
                              style: const TextStyle(fontSize: 12)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(coachSortOptionProvider.notifier).state =
                              val;
                        }
                      },
                    ),

                    // Map / List Toggle
                    SegmentedButton<VenueViewMode>(
                      segments: [
                        ButtonSegment(
                            value: VenueViewMode.list,
                            label: Text(context.tr('List')),
                            icon: Icon(Icons.view_list, size: 16)),
                        ButtonSegment(
                            value: VenueViewMode.map,
                            label: Text(context.tr('Map')),
                            icon: Icon(Icons.map, size: 16)),
                      ],
                      selected: {viewMode},
                      onSelectionChanged: (val) {
                        ref.read(coachViewModeProvider.notifier).state =
                            val.first;
                      },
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
                : coachesAsync.when(
                    data: (coaches) {
                      if (coaches.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            ref.invalidate(coachesListProvider);
                          },
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Padding(
                              padding: AppSpacing.insetAllLg,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 60),
                                  const Icon(Icons.person_search,
                                      size: 64, color: AppColors.textSecondary),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(context.tr('No coaches found'),
                                      style: AppTypography.h3),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    context.tr('Try adjusting your search query or filters.'),
                                    textAlign: TextAlign.center,
                                    style:
                                        TextStyle(color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  ElevatedButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(coachSearchQueryProvider.notifier)
                                          .state = '';
                                      ref
                                          .read(coachFilterProvider.notifier)
                                          .state = const CoachFilter();
                                    },
                                    child: Text(context.tr('Reset Search & Filters')),
                                  ),
                                  const SizedBox(height: 60),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(coachesListProvider);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md),
                          itemCount: coaches.length,
                          itemBuilder: (context, index) {
                            final coach = coaches[index];
                            String? distanceText;
                            if (userLat != null && userLng != null) {
                              final dist =
                                  DistanceCalculator.calculateDistanceInKm(
                                userLat,
                                userLng,
                                coach.latitude,
                                coach.longitude,
                              );
                              distanceText =
                                  DistanceCalculator.formatDistance(dist);
                            }

                            return CoachCard(
                              coach: coach,
                              distanceText: distanceText,
                              isFavorite: favorites.contains(coach.id),
                              onFavoriteToggle: () {
                                ref
                                    .read(favoriteCoachesProvider.notifier)
                                    .toggleFavorite(coach.id);
                              },
                            );
                          },
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(
                      child: Text(context.tr('Error loading coaches: {err}', {'err': '$err'})),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
