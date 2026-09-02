import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
                                color: Colors.amber, size: 18),
                            Text(
                              ' ${activeVenue.rating} (${activeVenue.reviewCount} reviews)',
                              style: AppTypography.bodySmall
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                icon: const Icon(Icons.directions_rounded,
                                    size: 18),
                                label: const Text('Directions',
                                    style: TextStyle(fontSize: 13)),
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
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                ),
                                onPressed: () => context
                                    .go('/ground/${activeVenue.venueId}'),
                                child: const Text('View & Book',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold)),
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
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Map Error: $err')),
          ),
        ],
      ),
    );
  }
}
