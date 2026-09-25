import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/sports_venue.dart';

class GroundCard extends StatelessWidget {
  final SportsVenue venue;
  final String? distanceText;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;
  final bool isFavorite;

  const GroundCard({
    super.key,
    required this.venue,
    this.distanceText,
    required this.onTap,
    this.onFavoriteToggle,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    final startingPriceText = GroundBookingPriceCalculator.formatPaiseToRupees(
        venue.startingPriceInPaise);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image Header with Badges
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(
                    venue.coverImage,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 160,
                      color: AppColors.surfaceContainerHigh,
                      child: const Center(
                        child: Icon(Icons.sports_soccer,
                            size: 48, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
                // Indoor / Outdoor Tag
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      venue.indoorOutdoor.displayName,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Verified Badge
                if (venue.isVerified)
                  Positioned(
                    top: 12,
                    right: 48,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified,
                              size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Favorite Icon
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                    onPressed: onFavoriteToggle,
                  ),
                ),
              ],
            ),
            // Card Content
            Padding(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          venue.name,
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '${venue.rating}',
                            style: AppTypography.bodySmall
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            ' (${venue.reviewCount})',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const SizedBox(height: 6),
                  // Ground Type & Environment Badges Row
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Ground Type Badge (Leather Pitch Ground, Box Cricket Turf, Tennis Court)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.primary.withAlpha(60)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(venue.groundTypeIcon, style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              venue.groundTypeDisplayName,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Environment Badge (Indoor / Outdoor)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: venue.isIndoor
                              ? Colors.purple.withAlpha(20)
                              : Colors.teal.withAlpha(20),
                          borderRadius: BorderRadius.circular(6),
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
                              size: 11,
                              color: venue.isIndoor
                                  ? Colors.purple
                                  : Colors.teal,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              venue.environmentName,
                              style: AppTypography.caption.copyWith(
                                color: venue.isIndoor
                                    ? Colors.purple
                                    : Colors.teal,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Location Address & Distance in km
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 15, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            venue.shortLocation,
                            if (distanceText != null && distanceText!.isNotEmpty)
                              distanceText!,
                          ].join(' • '),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Ground Booking Hours
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 5),
                      Text(
                        'Booking: ${venue.bookingHoursText}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (venue.facilities.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    // Facilities Pills (Top 3)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: venue.facilities
                          .where((f) => f.toLowerCase() != 'outdoor' && f.toLowerCase() != 'indoor')
                          .take(3)
                          .map((f) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline,
                                size: 12, color: AppColors.success),
                            const SizedBox(width: 3),
                            Text(
                              f,
                              style: AppTypography.caption
                                  .copyWith(color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                  const Divider(height: AppSpacing.md),
                  // Price & Action Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$startingPriceText/hour',
                            style: AppTypography.h3.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'onwards',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.calendar_month_outlined, size: 15),
                        label: const Text('Book Ground'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
