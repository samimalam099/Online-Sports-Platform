import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/maps/playxera_map_markers.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../domain/entities/sports_venue.dart';
import '../providers/ground_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VenueMapPage extends ConsumerStatefulWidget {
  const VenueMapPage({super.key});

  @override
  ConsumerState<VenueMapPage> createState() => _VenueMapPageState();
}

class _VenueMapPageState extends ConsumerState<VenueMapPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  SportsVenue? _selectedVenue;

  static const LatLng _defaultCenter = LatLng(26.8920, 75.8050); // Jaipur default

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final venuesAsync = ref.watch(venuesListProvider);
    final locationAsync = ref.watch(locationProvider);

    final userLocationData = locationAsync.asData?.value;
    final LatLng? userLatLng = (userLocationData?.latitude != null &&
            userLocationData?.longitude != null &&
            userLocationData!.latitude != 0.0 &&
            userLocationData.longitude != 0.0)
        ? LatLng(userLocationData.latitude!, userLocationData.longitude!)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Grounds on Map')),
        actions: [
          IconButton(
            icon: const Icon(Icons.travel_explore_rounded),
            tooltip: context.tr('Google Places Discovery'),
            onPressed: () => context.push('/google-nearby-sports'),
          ),
          IconButton(
            icon: const Icon(Icons.list_rounded),
            tooltip: context.tr('List View'),
            onPressed: () => context.go('/grounds'),
          ),
        ],
      ),
      body: Stack(
        children: [
          venuesAsync.when(
            data: (venues) {
              // Only include grounds with valid coordinates
              final validVenues = venues.where((v) => v.latitude != 0.0 && v.longitude != 0.0).toList();
              final activeVenue = _selectedVenue ?? (validVenues.isNotEmpty ? validVenues.first : null);

              final initialCenter = activeVenue != null
                  ? LatLng(activeVenue.latitude, activeVenue.longitude)
                  : (userLatLng ?? _defaultCenter);

              final markers = <Marker>[
                // User GPS pulse marker
                if (userLatLng != null)
                  PlayxeraMapMarkers.userLocationMarker(position: userLatLng),

                // Ground pins
                ...validVenues.map((venue) {
                  final isSelected = activeVenue?.id == venue.id;
                  return PlayxeraMapMarkers.groundMarker(
                    point: LatLng(venue.latitude, venue.longitude),
                    title: venue.name,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedVenue = venue;
                      });
                      _mapController.move(LatLng(venue.latitude, venue.longitude), 14.5);
                    },
                  );
                }),
              ];

              return PlayxeraUnifiedMap(
                controller: _mapController,
                initialCenter: initialCenter,
                initialZoom: 13.0,
                markers: markers,
                userLocation: userLatLng,
                showControls: true,
                showLayerToggle: true,
                onRecenterUser: () {
                  if (userLatLng != null) {
                    _mapController.move(userLatLng, 14.5);
                  }
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(context.tr('Unable to load grounds: {err}', {'err': '$err'}), textAlign: TextAlign.center),
              ),
            ),
          ),

          // Search & Filter Floating Card
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: context.tr('Search grounds (e.g. Cricket, Jaipur)...'),
                          border: InputBorder.none,
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref.read(venueSearchQueryProvider.notifier).state = '';
                                  },
                                )
                              : null,
                        ),
                        onChanged: (val) {
                          ref.read(venueSearchQueryProvider.notifier).state = val;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Selected Ground Ride-Hailing Preview Card
          venuesAsync.when(
            data: (venues) {
              final validVenues = venues.where((v) => v.latitude != 0.0 && v.longitude != 0.0).toList();
              if (validVenues.isEmpty) {
                return Positioned(
                  bottom: 24,
                  left: 16,
                  right: 16,
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.location_off_rounded, color: Colors.grey),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(context.tr('No grounds found with valid coordinates in this area.')),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final activeVenue = _selectedVenue ?? validVenues.first;
              final startingPrice = GroundBookingPriceCalculator.formatPaiseToRupees(
                activeVenue.startingPriceInPaise,
              );

              return Positioned(
                bottom: 20,
                left: 14,
                right: 14,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                activeVenue.name,
                                style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: activeVenue.isIndoor
                                    ? Colors.purple.withAlpha(25)
                                    : Colors.teal.withAlpha(25),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                activeVenue.environmentName,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: activeVenue.isIndoor ? Colors.purple : Colors.teal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                activeVenue.shortLocation,
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                            const SizedBox(width: 2),
                            Text(
                              '${activeVenue.rating}',
                              style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ' (${activeVenue.reviewCount})',
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                            const Spacer(),
                            Text(
                              '$startingPrice/hr',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  side: const BorderSide(color: AppColors.primary),
                                  foregroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                icon: const Icon(Icons.directions_rounded, size: 18),
                                label: Text(context.tr('Directions'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                onPressed: () {
                                  DirectionsLauncher.openRideHailingDirections(
                                    context,
                                    destinationLat: activeVenue.latitude,
                                    destinationLng: activeVenue.longitude,
                                    destinationTitle: activeVenue.name,
                                    destinationAddress: activeVenue.formattedAddress,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                icon: const Icon(Icons.calendar_month_outlined, size: 16),
                                label: Text(
                                  context.tr('Book Ground'),
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () => context.push('/ground/${activeVenue.id}'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
