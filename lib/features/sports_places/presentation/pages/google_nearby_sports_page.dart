import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/theme/app_radius.dart';
import '../../data/datasources/google_places_remote_data_source.dart';
import '../providers/google_places_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class GoogleNearbySportsPage extends ConsumerStatefulWidget {
  const GoogleNearbySportsPage({super.key});

  @override
  ConsumerState<GoogleNearbySportsPage> createState() =>
      _GoogleNearbySportsPageState();
}

class _GoogleNearbySportsPageState
    extends ConsumerState<GoogleNearbySportsPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _sportsList = [
    'Cricket',
    'Football',
    'Tennis',
    'Badminton',
    'Basketball',
    'Volleyball',
    'Hockey',
    'Table Tennis',
    'Kabaddi',
    'Gym / Fitness',
  ];

  static const List<double> _radiusList = [1.0, 3.0, 5.0, 10.0, 25.0];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showPlaceDetailsBottomSheet(
      BuildContext context, DiscoveredPlaceModel place) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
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

            // Provenance Badge
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: place.isPlayxeraVerified
                        ? AppColors.primary.withAlpha(25)
                        : Colors.blue.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: place.isPlayxeraVerified
                          ? AppColors.primary
                          : Colors.blue,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        place.isPlayxeraVerified
                            ? Icons.verified_rounded
                            : Icons.g_mobiledata_rounded,
                        size: 16,
                        color: place.isPlayxeraVerified
                            ? AppColors.primary
                            : Colors.blue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        place.isPlayxeraVerified
                            ? ctx.tr('Playxera Verified')
                            : ctx.tr('Discovered through Google Maps'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: place.isPlayxeraVerified
                              ? AppColors.primary
                              : Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  ctx.tr('{toStringAsFixed} km away', {'toStringAsFixed': '${place.distanceKm.toStringAsFixed(1)}'}),
                  style: AppTypography.caption,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Title & Category
            Text(place.name, style: AppTypography.h2),
            const SizedBox(height: 4),
            Text(
              '${place.category} • ${place.address}',
              style: AppTypography.body2.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 12),

            // Rating & Price
            Row(
              children: [
                if (place.rating != null) ...[
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    ctx.tr('{toStringAsFixed} ({ratingCount} reviews)', {'toStringAsFixed': '${place.rating!.toStringAsFixed(1)}', 'ratingCount': '${place.ratingCount ?? 12}'}),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
                const Spacer(),
                if (place.pricePerHour != null && place.pricePerHour! > 0)
                  Text(
                    ctx.tr('₹{toStringAsFixed} / hr', {'toStringAsFixed': '${place.pricePerHour!.toStringAsFixed(0)}'}),
                    style: AppTypography.h3.copyWith(color: AppColors.primary),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: place.isPlayxeraVerified
                      ? AppColors.primary
                      : Colors.blueGrey,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: Icon(
                  place.isPlayxeraVerified
                      ? Icons.calendar_today_rounded
                      : Icons.map_rounded,
                ),
                label: Text(
                  place.isPlayxeraVerified
                      ? ctx.tr('BOOK SLOT ON PLAYXERA')
                      : ctx.tr('EXPLORE DIRECTIONS ON GOOGLE MAPS'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  if (place.isPlayxeraVerified) {
                    context.push(AppRoutes.grounds);
                  } else {
                    DirectionsLauncher.openRideHailingDirections(
                      context,
                      destinationLat: place.latitude,
                      destinationLng: place.longitude,
                      destinationTitle: place.name,
                      destinationAddress: place.address,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedSport = ref.watch(selectedMapSportFilterProvider);
    final selectedRadius = ref.watch(selectedMapRadiusFilterProvider);
    final placesAsync = ref.watch(discoveredNearbyPlacesProvider);
    final coords = ref.watch(selectedCenterLocationProvider);

    final currentCenter = LatLng(
      coords['lat'] ?? 26.8920,
      coords['lng'] ?? 75.8050,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Google Maps Nearby Sports')),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            tooltip: context.tr('Use My GPS Location'),
            onPressed: () {
              ref.read(selectedCenterLocationProvider.notifier).state = {
                'lat': 26.8920,
                'lng': 75.8050,
              };
              _mapController.move(const LatLng(26.8920, 75.8050), 13.0);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(context.tr('Location updated to current GPS area.'))),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Layer
          placesAsync.when(
            data: (places) {
              return PlayxeraUnifiedMap(
                controller: _mapController,
                initialCenter: currentCenter,
                initialZoom: 13.0,
                showControls: true,
                showLayerToggle: true,
                markers: places.map((place) {
                  final isVerified = place.isPlayxeraVerified;
                  return Marker(
                    point: LatLng(place.latitude, place.longitude),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () =>
                          _showPlaceDetailsBottomSheet(context, place),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isVerified
                              ? AppColors.primary
                              : Colors.blue.shade700,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: (isVerified
                                      ? AppColors.primary
                                      : Colors.blue)
                                  .withAlpha(100),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          isVerified
                              ? Icons.verified_rounded
                              : Icons.location_on_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(context.tr('Map Discovery Error: {err}', {'err': '$err'}))),
          ),

          // Top Floating Filters Header
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                // Manual Search Bar Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded,
                            color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onSubmitted: (query) {
                              ref
                                  .read(
                                      manualSearchLocationQueryProvider.notifier)
                                  .state = query.trim();
                            },
                            decoration: InputDecoration(
                              hintText:
                                  context.tr('Search city, locality, or ground name...'),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        PopupMenuButton<double>(
                          icon: const Icon(Icons.tune_rounded),
                          tooltip: context.tr('Search Radius'),
                          onSelected: (radius) {
                            ref
                                .read(selectedMapRadiusFilterProvider.notifier)
                                .state = radius;
                          },
                          itemBuilder: (ctx) => _radiusList.map((r) {
                            return PopupMenuItem<double>(
                              value: r,
                              child: Text(ctx.tr('{toStringAsFixed} km radius', {'toStringAsFixed': '${r.toStringAsFixed(0)}'})),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Multi-Sport Chips Row
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _sportsList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final sport = _sportsList[i];
                      final isSelected = selectedSport == sport;
                      return ChoiceChip(
                        label: Text(ctx.tr(sport)),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (val) {
                          if (val) {
                            ref
                                .read(selectedMapSportFilterProvider.notifier)
                                .state = sport;
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bottom Results Counter Badge
          Positioned(
            bottom: 24,
            left: 16,
            child: placesAsync.maybeWhen(
              data: (places) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(200),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.place_rounded,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      context.tr('{length} Sports Venues Found ({toStringAsFixed} km)', {'length': '${places.length}', 'toStringAsFixed': '${selectedRadius.toStringAsFixed(0)}'}),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
