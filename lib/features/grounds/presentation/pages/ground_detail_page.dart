import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/maps/playxera_map_markers.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/sports_venue.dart';
import '../providers/ground_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class GroundDetailPage extends ConsumerWidget {
  final String groundId;

  const GroundDetailPage({super.key, required this.groundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venueAsync = ref.watch(venueDetailsProvider(groundId));
    final equipmentsAsync = ref.watch(venueEquipmentsProvider(groundId));
    final reviewsAsync = ref.watch(venueReviewsProvider(groundId));
    final favorites = ref.watch(favoriteVenuesProvider);
    final isFav = favorites.contains(groundId);

    return venueAsync.when(
      data: (venue) {
        if (venue == null) {
          return Scaffold(
            appBar: AppBar(title: Text(context.tr('Ground Details'))),
            body: Center(child: Text(context.tr('Venue not found'))),
          );
        }

        final startingPriceText =
            GroundBookingPriceCalculator.formatPaiseToRupees(
                venue.startingPriceInPaise);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Cover Image Header AppBar with Multi-Image Support
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                actions: [
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                    ),
                    onPressed: () {
                      ref
                          .read(favoriteVenuesProvider.notifier)
                          .toggleFavorite(venue.id);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.tr('Sharing {name}...', {'name': '${venue.name}'}))),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _DetailImageCarousel(venue: venue),
                ),
              ),

              // Main Details Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name & Verification Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              venue.name,
                              style: AppTypography.h1
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (venue.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified,
                                      size: 16, color: AppColors.success),
                                  const SizedBox(width: 4),
                                  Text(
                                    context.tr('Verified'),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),

                      const SizedBox(height: 8),
                      // Ground Type & Environment Badges Row
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primary.withAlpha(60)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(venue.groundTypeIcon, style: const TextStyle(fontSize: 14)),
                                const SizedBox(width: 5),
                                Text(
                                  venue.groundTypeDisplayName,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: venue.isIndoor
                                  ? Colors.purple.withAlpha(20)
                                  : Colors.teal.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: venue.isIndoor
                                    ? Colors.purple.withAlpha(60)
                                    : Colors.teal.withAlpha(60),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  venue.isIndoor
                                      ? Icons.roofing_rounded
                                      : Icons.wb_sunny_outlined,
                                  size: 14,
                                  color: venue.isIndoor
                                      ? Colors.purple
                                      : Colors.teal,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  venue.environmentName,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: venue.isIndoor
                                        ? Colors.purple
                                        : Colors.teal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Booking Hours Banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_filled_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('Ground Booking Hours:'),
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                venue.bookingHoursText,
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Rating & Reviews Summary
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            '${venue.rating}',
                            style: AppTypography.h3
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('({reviewCount} reviews)', {'reviewCount': '${venue.reviewCount}'}),
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),

                      // Sports Offered
                      Text(context.tr('Available Sports'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: venue.sports.map((sport) {
                          return Chip(
                            avatar: const Icon(Icons.sports,
                                size: 16, color: AppColors.primary),
                            label: Text(context.tr(sport).toUpperCase()),
                            backgroundColor:
                                AppColors.primary.withOpacity(0.08),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Description
                      Text(context.tr('About Venue'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(venue.description, style: AppTypography.bodyMedium),
                      const SizedBox(height: AppSpacing.md),

                      // Location & Map Action
                      Text(context.tr('Location & Directions'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              venue.formattedAddress,
                              style: AppTypography.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (venue.latitude != 0.0 && venue.longitude != 0.0) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 170,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.lightBorder),
                            ),
                            child: Stack(
                              children: [
                                AbsorbPointer(
                                  absorbing: true,
                                  child: PlayxeraUnifiedMap(
                                    initialCenter: LatLng(venue.latitude, venue.longitude),
                                    initialZoom: 15.0,
                                    showControls: false,
                                    showLayerToggle: false,
                                    markers: [
                                      PlayxeraMapMarkers.groundMarker(
                                        point: LatLng(venue.latitude, venue.longitude),
                                        title: venue.name,
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned.fill(
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () {
                                        DirectionsLauncher.openRideHailingDirections(
                                          context,
                                          destinationLat: venue.latitude,
                                          destinationLng: venue.longitude,
                                          destinationTitle: venue.name,
                                          destinationAddress: venue.formattedAddress,
);
                                      },
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.75),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.touch_app_rounded, color: Colors.white, size: 14),
                                        SizedBox(width: 4),
                                        Text(
                                          context.tr('Tap to view route'),
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.navigation_rounded, size: 18),
                                label: Text(context.tr('Get Directions')),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {
                                  DirectionsLauncher.openRideHailingDirections(
                                    context,
                                    destinationLat: venue.latitude,
                                    destinationLng: venue.longitude,
                                    destinationTitle: venue.name,
                                          destinationAddress: venue.formattedAddress,
);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton.outlined(
                              tooltip: context.tr('Open in Google Maps'),
                              icon: const Icon(Icons.open_in_new, color: AppColors.primary),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.all(12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                DirectionsLauncher.launchDirections(
                                  destinationLat: venue.latitude,
                                  destinationLng: venue.longitude,
                                  destinationTitle: venue.name,
                                  destinationAddress: venue.formattedAddress,
                                );
                              },
                            ),
                          ],
                        ),
                      ] else ...[
                        OutlinedButton.icon(
                          icon: const Icon(Icons.directions),
                          label: Text(context.tr('Get Directions on Google Maps')),
                          onPressed: () {
                            DirectionsLauncher.launchDirections(
                              destinationLat: venue.latitude,
                              destinationLng: venue.longitude,
                              destinationTitle: venue.name,
                                  destinationAddress: venue.formattedAddress,
                            );
                          },
                        ),
                      ],
                      const Divider(height: AppSpacing.lg),

                      // Operating Hours
                      Text(context.tr('Operating Hours'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              color: AppColors.textSecondary, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '${venue.operatingHours.openingTime} – ${venue.operatingHours.closingTime}',
                            style: AppTypography.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 8),
                          Text('(${venue.operatingHours.day})',
                              style: AppTypography.caption),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Venue Photo Gallery Section
                      if (venue.gallery.length > 1) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              context.tr('Ground Photos ({length})', {'length': '${venue.gallery.length}'}),
                              style: AppTypography.h3
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              context.tr('Swipe to view'),
                              style: AppTypography.caption
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          height: 90,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: venue.gallery.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, idx) {
                              final img = venue.gallery[idx];
                              final resolved = ImageUrlHelper.normalize(img);
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  resolved,
                                  width: 120,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 120,
                                    height: 90,
                                    color: AppColors.surfaceContainerHigh,
                                    child: const Icon(Icons.sports_soccer,
                                        color: AppColors.textSecondary),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      // Facilities List
                      Text(context.tr('Amenities & Facilities'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: venue.facilities.map((fac) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle,
                                  color: AppColors.success, size: 16),
                              const SizedBox(width: 4),
                              Text(fac, style: AppTypography.bodySmall),
                            ],
                          );
                        }).toList(),
                      ),
                      const Divider(height: AppSpacing.lg),

                      // Equipment Rental Foundation
                      equipmentsAsync.when(
                        data: (equipments) {
                          if (equipments.isEmpty) return const SizedBox();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('Optional Equipment Rental'),
                                  style: AppTypography.h3
                                      .copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: AppSpacing.xs),
                              ...equipments.map((eq) {
                                final eqPrice = GroundBookingPriceCalculator
                                    .formatPaiseToRupees(
                                        eq.pricePerSessionInPaise);
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.sports_tennis,
                                      color: AppColors.primary),
                                  title: Text(eq.name),
                                  subtitle: Text(context.tr('{eqPrice} per session', {'eqPrice': '$eqPrice'})),
                                );
                              }),
                              const Divider(height: AppSpacing.lg),
                            ],
                          );
                        },
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),

                      // Venue Rules
                      Text(context.tr('Venue Rules'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      ...venue.rules.map((rule) => Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                Expanded(
                                    child: Text(rule,
                                        style: AppTypography.bodySmall)),
                              ],
                            ),
                          )),
                      const Divider(height: AppSpacing.lg),

                      // Reviews List
                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) return const SizedBox();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('Ratings & Reviews'),
                                  style: AppTypography.h3
                                      .copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: AppSpacing.sm),
                              ...reviews.map((rev) => Container(
                                    margin: const EdgeInsets.only(
                                        bottom: AppSpacing.sm),
                                    padding: AppSpacing.insetAllSm,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(rev.userName,
                                                style: AppTypography.bodySmall
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            Row(
                                              children: [
                                                const Icon(Icons.star,
                                                    size: 14,
                                                    color: Colors.amber),
                                                Text('${rev.rating}',
                                                    style: AppTypography.caption
                                                        .copyWith(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(rev.comment,
                                            style: AppTypography.caption),
                                      ],
                                    ),
                                  )),
                            ],
                          );
                        },
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 80), // Padding for sticky bar
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Sticky Bottom Bar for Booking
          bottomSheet: Container(
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Starting from'),
                        style: AppTypography.caption
                            .copyWith(color: AppColors.textSecondary)),
                    Text(
                      '$startingPriceText/hour',
                      style: AppTypography.h2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    context.push('/ground/${venue.id}/book');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(context.tr('Book Now'),
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, __) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Ground Details'))),
        body: AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }
}

class _DetailImageCarousel extends StatefulWidget {
  final SportsVenue venue;

  const _DetailImageCarousel({required this.venue});

  @override
  State<_DetailImageCarousel> createState() => _DetailImageCarouselState();
}

class _DetailImageCarouselState extends State<_DetailImageCarousel> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  static List<String> _getSportFallbackImages(SportsVenue venue) {
    final type = venue.facilityType.toLowerCase();
    final sportsLower = venue.sports.map((s) => s.toLowerCase()).toList();

    bool matches(String term) =>
        type.contains(term) || sportsLower.any((s) => s.contains(term));

    if (matches('box')) {
      return [
        'assets/images/box_cricket_turf.jpg',
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('leather')) {
      return [
        'https://images.unsplash.com/photo-1587385789097-0197a7fbd179?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('cricket')) {
      return [
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('football') || matches('futsal')) {
      return [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('badminton')) {
      return [
        'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('table tennis')) {
      return [
        'https://images.unsplash.com/photo-1609710228159-0fa9bd7c0827?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('pickleball')) {
      return [
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('tennis')) {
      return [
        'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('basketball')) {
      return [
        'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('volleyball')) {
      return [
        'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('swim')) {
      return [
        'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('kabaddi')) {
      return [
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('squash')) {
      return [
        'https://images.unsplash.com/photo-1558365849-6ebd8b0454b2?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('hockey')) {
      return [
        'https://images.unsplash.com/photo-1580748141549-71748dbe0bdc?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('athletics') || matches('track')) {
      return [
        'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?auto=format&fit=crop&w=800&q=80',
      ];
    }
    return [
      'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
    ];
  }

  List<String> _resolveImages(SportsVenue venue) {
    final List<String> rawList = [];
    if (venue.gallery.isNotEmpty) {
      for (final img in venue.gallery) {
        if (img.trim().isNotEmpty && !img.contains('placeholder')) {
          rawList.add(img);
        }
      }
    }
    if (rawList.isEmpty && venue.coverImage.isNotEmpty && !venue.coverImage.contains('placeholder')) {
      rawList.add(venue.coverImage);
    }
    if (rawList.isEmpty) {
      rawList.addAll(_getSportFallbackImages(venue));
    }

    return rawList.map((img) => ImageUrlHelper.normalize(img)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final images = _resolveImages(widget.venue);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (images.length > 1)
          PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, idx) {
              final img = images[idx];
              return img.startsWith('assets/')
                  ? Image.asset(
                      img,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surfaceContainerHigh,
                        child: const Icon(Icons.sports_soccer, size: 64, color: AppColors.textSecondary),
                      ),
                    )
                  : Image.network(
                      img,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surfaceContainerHigh,
                        child: const Icon(Icons.sports_soccer, size: 64, color: AppColors.textSecondary),
                      ),
                    );
            },
          )
        else
          images.first.startsWith('assets/')
              ? Image.asset(
                  images.first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceContainerHigh,
                    child: const Icon(Icons.sports_soccer, size: 64, color: AppColors.textSecondary),
                  ),
                )
              : Image.network(
                  images.first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceContainerHigh,
                    child: const Icon(Icons.sports_soccer, size: 64, color: AppColors.textSecondary),
                  ),
                ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.4),
                Colors.transparent,
                Colors.black.withOpacity(0.7),
              ],
            ),
          ),
        ),
        if (images.length > 1) ...[
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(images.length, (idx) {
                    final isSelected = idx == _currentIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: isSelected ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24, width: 0.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_library_outlined, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    '${_currentIndex + 1}/${images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
