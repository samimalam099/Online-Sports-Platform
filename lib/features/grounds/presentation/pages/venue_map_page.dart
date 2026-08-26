import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/venue_profile.dart';
import '../providers/venue_management_providers.dart';

class VenueMapPage extends ConsumerStatefulWidget {
  const VenueMapPage({super.key});

  @override
  ConsumerState<VenueMapPage> createState() => _VenueMapPageState();
}

class _VenueMapPageState extends ConsumerState<VenueMapPage> {
  VenueProfile? _selectedVenue;

  @override
  Widget build(BuildContext context) {
    final venuesAsync = ref.watch(searchedVenuesProvider);
    final mapsService = ref.watch(mapsServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Discovery - India Venues'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_rounded),
            onPressed: () => context.go('/grounds'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Background Representation
          Container(
            color: const Color(0xFFE5E9EF),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_rounded,
                      size: 80, color: AppColors.primary),
                  AppSpacing.gapMd,
                  Text('Interactive Google Maps View',
                      style: AppTypography.heading3),
                  Text('Displaying verified sports grounds across India',
                      style: AppTypography.caption),
                ],
              ),
            ),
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
                          ref.read(venueSearchQueryProvider.notifier).state =
                              val;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Venue Markers & Selected Preview Card
          venuesAsync.when(
            data: (venues) {
              if (venues.isEmpty) return const SizedBox.shrink();

              // Default selected venue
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
                              label: Text(
                                  activeVenue.environment.name.toUpperCase()),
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
                            const Icon(Icons.star_rounded,
                                color: Colors.amber, size: 20),
                            Text(
                                ' ${activeVenue.rating} (${activeVenue.reviewCount} reviews)'),
                            const Spacer(),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.directions_rounded,
                                  size: 18),
                              label: const Text('Directions'),
                              onPressed: () async {
                                final url = await mapsService.getDirections(
                                  originLat: 26.8920,
                                  originLng: 75.8050,
                                  destLat: activeVenue.latitude,
                                  destLng: activeVenue.longitude,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Opening Directions: $url')),
                                  );
                                }
                              },
                            ),
                            AppSpacing.gapSm,
                            ElevatedButton(
                              onPressed: () =>
                                  context.go('/ground/${activeVenue.venueId}'),
                              child: const Text('View & Book'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Map Error: $err')),
          ),
        ],
      ),
    );
  }
}
