import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/sports_venue.dart';

class GroundCard extends StatefulWidget {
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
  State<GroundCard> createState() => _GroundCardState();
}

class _GroundCardState extends State<GroundCard> {
  int _currentImageIndex = 0;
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
    if (matches('tennis cricket')) {
      return [
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('cricket')) {
      return [
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('football') || matches('futsal') || matches('soccer')) {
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
        'https://images.unsplash.com/photo-1534158914592-062992fbe900?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('pickleball')) {
      return [
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1622163642998-1ea32b0bbc67?auto=format&fit=crop&w=800&q=80',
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
        'https://images.unsplash.com/photo-1519861531473-9200262188bf?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('volleyball')) {
      return [
        'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1592656094267-764a45160876?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('swim')) {
      return [
        'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1576013551627-0cc20b96c2a7?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('kabaddi')) {
      return [
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
      ];
    }
    if (matches('kho')) {
      return [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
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
    if (matches('athletics') || matches('running') || matches('track')) {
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

  Widget _buildImageItem(String url) {
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 160,
          color: AppColors.surfaceContainerHigh,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.venue.groundTypeIcon, style: const TextStyle(fontSize: 36)),
                const SizedBox(height: 6),
                Text(
                  widget.venue.facilityType,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Image.network(
      url,
      height: 160,
      width: double.infinity,
      cacheWidth: 600,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 160,
          color: AppColors.surfaceContainerHigh,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        height: 160,
        color: AppColors.surfaceContainerHigh,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.venue.groundTypeIcon, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 6),
              Text(
                widget.venue.facilityType,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final distanceText = widget.distanceText;
    final onTap = widget.onTap;
    final onFavoriteToggle = widget.onFavoriteToggle;
    final isFavorite = widget.isFavorite;

    final startingPriceText = GroundBookingPriceCalculator.formatPaiseToRupees(
        venue.startingPriceInPaise);
    final images = _resolveImages(venue);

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
            // Cover Image Header with Badges & Multi-Image Carousel
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: images.length > 1
                        ? PageView.builder(
                            controller: _pageController,
                            itemCount: images.length,
                            onPageChanged: (idx) {
                              setState(() => _currentImageIndex = idx);
                            },
                            itemBuilder: (context, idx) {
                              return GestureDetector(
                                onTap: onTap,
                                child: _buildImageItem(images[idx]),
                              );
                            },
                          )
                        : GestureDetector(
                            onTap: onTap,
                            child: _buildImageItem(images.first),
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
                      context.tr(venue.indoorOutdoor.displayName),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Multi-Image Dots Indicator (Centered at bottom)
                if (images.length > 1)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(images.length, (idx) {
                            final isSelected = idx == _currentImageIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                              width: isSelected ? 14 : 5,
                              height: 5,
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
                // Multi-Image Counter Pill (Bottom Right)
                if (images.length > 1)
                  Positioned(
                    bottom: 10,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24, width: 0.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            '${_currentImageIndex + 1}/${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Left Navigation Arrow (when not on first photo)
                if (images.length > 1 && _currentImageIndex > 0)
                  Positioned(
                    left: 8,
                    top: 66,
                    child: GestureDetector(
                      onTap: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                // Right Navigation Arrow (when not on last photo)
                if (images.length > 1 && _currentImageIndex < images.length - 1)
                  Positioned(
                    right: 8,
                    top: 66,
                    child: GestureDetector(
                      onTap: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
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
                            context.tr('Verified'),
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
                              context.tr(venue.groundTypeDisplayName),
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
                              context.tr(venue.environmentName),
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
                      // Playing Area Badge (synced with owner's custom area)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.amber.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.amber.withAlpha(90)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.aspect_ratio_rounded,
                              size: 11,
                              color: Colors.amber.shade900,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                venue.groundAreaText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.amber.shade900,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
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
                            if (distanceText != null && distanceText.isNotEmpty)
                              distanceText,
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
                        '${context.tr('Booking')}: ${venue.bookingHoursText}',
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
                              context.tr(f),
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
                            '$startingPriceText/${context.tr('hour')}',
                            style: AppTypography.h3.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            context.tr('onwards'),
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if ((venue.latitude != 0.0 && venue.longitude != 0.0) || venue.address.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  DirectionsLauncher.launchDirections(
                                    destinationLat: venue.latitude,
                                    destinationLng: venue.longitude,
                                    destinationTitle: venue.name,
                                    destinationAddress: venue.formattedAddress,
                                  );
                                },
                                icon: const Icon(Icons.directions, size: 15),
                                label: Text(context.tr('Directions')),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.primary),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  visualDensity: VisualDensity.compact,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: onTap,
                            icon: const Icon(Icons.calendar_month_outlined, size: 15),
                            label: Text(context.tr('Book')),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
