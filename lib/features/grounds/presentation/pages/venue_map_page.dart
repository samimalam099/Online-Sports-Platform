import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/theme/app_radius.dart';
import '../../domain/entities/venue_profile.dart';
import '../providers/venue_management_providers.dart';

class VenueMapPage extends ConsumerStatefulWidget {
  const VenueMapPage({super.key});

  @override
  ConsumerState<VenueMapPage> createState() => _VenueMapPageState();
}

class _VenueMapPageState extends ConsumerState<VenueMapPage> {
  final MapController _mapController = MapController();
  VenueProfile? _selectedVenue;

  static const LatLng _defaultCenter = LatLng(26.8920, 75.8050);

  List<Marker> _buildVenueMarkers(List<VenueProfile> venues) {
    return venues.map((venue) {
      final isSelected = _selectedVenue?.venueId == venue.venueId;
      return Marker(
        point: LatLng(venue.latitude, venue.longitude),
        width: isSelected ? 48 : 40,
        height: isSelected ? 48 : 40,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedVenue = venue;
            });
            _mapController.move(LatLng(venue.latitude, venue.longitude), 14.0);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.secondary : AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? AppColors.secondary : AppColors.primary).withOpacity(0.4),
                  blurRadius: isSelected ? 10 : 6,
                  spreadRadius: isSelected ? 3 : 1,
                ),
              ],
              border: Border.all(color: Colors.white, width: 2.5),
            ),
            child: const Icon(
              Icons.sports_soccer_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final venuesAsync = ref.watch(searchedVenuesProvider);
    final mapsService = ref.watch(mapsServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Discovery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.travel_explore_rounded),
            tooltip: 'Google Places Discovery',
            onPressed: () => context.push('/google-nearby-sports'),
          ),
          IconButton(
            icon: const Icon(Icons.list_rounded),
            onPressed: () => context.go('/grounds'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // OpenStreetMap Container
          venuesAsync.when(
            data: (venues) {
              final activeVenue = _selectedVenue ?? (venues.isNotEmpty ? venues.first : null);
              final initialCenter = activeVenue != null
                  ? LatLng(activeVenue.latitude, activeVenue.longitude)
                  : _defaultCenter;

              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: initialCenter,
                  initialZoom: 12.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.sports_platform',
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                        onTap: () {},
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: _buildVenueMarkers(venues),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Map Error: $err')),
          ),

          // Search & Filter Header
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: AppSpacing.insetAllSm,
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.primary),
                    AppSpacing.gapSm,
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search grounds (e.g. Jaipur, Badminton)',
                          border: InputBorder.none,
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

          // Floating Recenter Button
          Positioned(
            right: 16,
            bottom: 220,
            child: FloatingActionButton.small(
              heroTag: 'recenter_venue_map',
              backgroundColor: Theme.of(context).cardTheme.color,
              foregroundColor: AppColors.primary,
              onPressed: () {
                final venues = venuesAsync.asData?.value;
                if (venues != null && venues.isNotEmpty) {
                  final target = _selectedVenue ?? venues.first;
                  _mapController.move(LatLng(target.latitude, target.longitude), 13.5);
                } else {
                  _mapController.move(_defaultCenter, 13.0);
                }
              },
              child: const Icon(Icons.my_location_rounded),
            ),
          ),

          // Selected Venue Preview Card
          venuesAsync.when(
            data: (venues) {
              if (venues.isEmpty) {
                return Positioned(
                  bottom: 24,
                  left: 16,
                  right: 16,
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: const [
                          Icon(Icons.location_off_rounded, color: Colors.grey),
                          SizedBox(width: 12),
                          Text('No grounds available in this area.'),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final activeVenue = _selectedVenue ?? venues.first;

              return Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: Card(
                  elevation: 6,
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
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
                                style: AppTypography.heading3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Chip(
                              label: Text(activeVenue.environment.name.toUpperCase()),
                              backgroundColor: AppColors.primary.withAlpha(20),
                            ),
                          ],
                        ),
                        AppSpacing.gapXs,
                        Text(
                          '${activeVenue.city}, ${activeVenue.state} • ${activeVenue.sports.join(", ")}',
                          style: AppTypography.caption,
                        ),
                        AppSpacing.gapSm,
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                            Text(
                              ' ${activeVenue.rating} (${activeVenue.reviewCount} reviews)',
                              style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                icon: const Icon(Icons.directions_rounded, size: 18),
                                label: const Text('Directions', style: TextStyle(fontSize: 13)),
                                onPressed: () async {
                                  final url = await mapsService.getDirections(
                                    originLat: 26.8920,
                                    originLng: 75.8050,
                                    destLat: activeVenue.latitude,
                                    destLng: activeVenue.longitude,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Opening OpenStreetMap Directions: $url')),
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                onPressed: () => context.go('/ground/${activeVenue.venueId}'),
                                child: const Text(
                                  'View & Book',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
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
