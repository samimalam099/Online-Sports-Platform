import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../providers/ground_providers.dart';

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
            appBar: AppBar(title: const Text('Ground Details')),
            body: const Center(child: Text('Venue not found')),
          );
        }

        final startingPriceText =
            GroundBookingPriceCalculator.formatPaiseToRupees(
                venue.startingPriceInPaise);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Cover Image Header AppBar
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
                        SnackBar(content: Text('Sharing ${venue.name}...')),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        venue.coverImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.surfaceContainerHigh,
                          child: const Icon(Icons.sports_soccer,
                              size: 64, color: AppColors.textSecondary),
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
                    ],
                  ),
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
                                    'Verified',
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
                              'Ground Booking Hours:',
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
                            '(${venue.reviewCount} reviews)',
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),

                      // Sports Offered
                      Text('Available Sports',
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
                            label: Text(sport.toUpperCase()),
                            backgroundColor:
                                AppColors.primary.withOpacity(0.08),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Description
                      Text('About Venue',
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(venue.description, style: AppTypography.bodyMedium),
                      const SizedBox(height: AppSpacing.md),

                      // Location & Map Action
                      Text('Location & Directions',
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              venue.formattedAddress,
                              style: AppTypography.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.directions),
                        label: const Text('Get Directions on Google Maps'),
                        onPressed: () {
                          DirectionsLauncher.launchDirections(
                            destinationLat: venue.latitude,
                            destinationLng: venue.longitude,
                            destinationTitle: venue.name,
                          );
                        },
                      ),
                      const Divider(height: AppSpacing.lg),

                      // Operating Hours
                      Text('Operating Hours',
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

                      // Facilities List
                      Text('Amenities & Facilities',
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
                              Text('Optional Equipment Rental',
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
                                  subtitle: Text('$eqPrice per session'),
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
                      Text('Venue Rules',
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
                              Text('Ratings & Reviews',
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
                    Text('Starting from',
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
                  child: const Text('Book Now',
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
        appBar: AppBar(title: const Text('Ground Details')),
        body: Center(child: Text('Error: $err')),
      ),
    );
  }
}
