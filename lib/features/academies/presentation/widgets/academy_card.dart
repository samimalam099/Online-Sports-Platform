import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/academy_entity.dart';
import '../providers/favorite_academies_provider.dart';

class AcademyCard extends ConsumerStatefulWidget {
  final AcademyEntity academy;

  const AcademyCard({
    super.key,
    required this.academy,
  });

  @override
  ConsumerState<AcademyCard> createState() => _AcademyCardState();
}

class _AcademyCardState extends ConsumerState<AcademyCard> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> _resolveImages(AcademyEntity academy) {
    final imgs = <String>[];
    if (academy.coverImage.isNotEmpty) imgs.add(academy.coverImage);
    for (final img in academy.gallery) {
      if (img.isNotEmpty && !imgs.contains(img)) {
        imgs.add(img);
      }
    }
    return imgs;
  }

  String _extractMeta(String desc, String key) {
    final m = RegExp('^$key:\\s*(.+)\$', multiLine: true, caseSensitive: false)
        .firstMatch(desc);
    return m?.group(1)?.trim() ?? '';
  }

  String _resolveEnvironment(AcademyEntity academy) {
    final meta = _extractMeta(academy.description, 'Environment').toUpperCase();
    if (meta == 'INDOOR') return 'Indoor';
    if (meta == 'BOTH') return 'Both';
    for (final f in academy.facilities) {
      final n = f.name.toLowerCase();
      if (n == 'indoor') return 'Indoor';
      if (n.contains('indoor') && n.contains('outdoor')) return 'Both';
    }
    return 'Outdoor';
  }

  Widget _buildImageItem(String rawUrl) {
    final fallback = Container(
      height: 160,
      color: AppColors.surfaceContainerHigh,
      child: const Center(
        child: Icon(
          Icons.school_rounded,
          size: 42,
          color: AppColors.primary,
        ),
      ),
    );
    if (rawUrl.startsWith('data:image')) {
      final comma = rawUrl.indexOf(',');
      if (comma > -1) {
        try {
          final cleaned = rawUrl.substring(comma + 1).replaceAll(RegExp(r'\s+'), '');
          return Image.memory(
            base64Decode(cleaned),
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          );
        } catch (_) {}
      }
    }
    return Image.network(
      ImageUrlHelper.normalize(rawUrl),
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
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final academy = widget.academy;
    final favorites = ref.watch(favoriteAcademiesProvider);
    final isFav = favorites.contains(academy.id);
    final images = _resolveImages(academy);
    final environment = _resolveEnvironment(academy);
    final isIndoor = environment == 'Indoor';
    final areaText = _extractMeta(academy.description, 'Playing Area');
    final openTime = _extractMeta(academy.description, 'Opening Time');
    final closeTime = _extractMeta(academy.description, 'Closing Time');
    final timingText = openTime.isNotEmpty && closeTime.isNotEmpty
        ? '$openTime – $closeTime'
        : '06:00 – 21:00';
    final formattedDist = academy.distanceInKm != null
        ? DistanceCalculator.formatDistance(academy.distanceInKm!)
        : '';

    final displayFacilities = academy.facilities
        .map((f) => f.name)
        .where((n) =>
            n.isNotEmpty &&
            n.toLowerCase() != 'outdoor' &&
            n.toLowerCase() != 'indoor' &&
            n.toLowerCase() != 'indoor & outdoor')
        .take(3)
        .toList();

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
        onTap: () => context.push('/academy/${academy.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Edge-to-edge Cover Image Header (matching GroundCard)
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: images.isEmpty
                        ? Container(
                            color: AppColors.surfaceContainerHigh,
                            child: const Center(
                              child: Icon(
                                Icons.school_rounded,
                                size: 48,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : images.length > 1
                            ? PageView.builder(
                                controller: _pageController,
                                itemCount: images.length,
                                onPageChanged: (idx) {
                                  setState(() => _currentImageIndex = idx);
                                },
                                itemBuilder: (_, idx) =>
                                    _buildImageItem(images[idx]),
                              )
                            : _buildImageItem(images.first),
                  ),
                ),
                // Environment Pill (top-left)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.tr(environment),
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                // Verified + Favorite (top-right)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (academy.isVerified)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16A34A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                context.tr('Verified'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      InkWell(
                        onTap: () => ref
                            .read(favoriteAcademiesProvider.notifier)
                            .toggleFavorite(academy.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.28),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? Colors.redAccent : Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Next arrow (multi-image)
                if (images.length > 1 &&
                    _currentImageIndex < images.length - 1)
                  Positioned(
                    right: 8,
                    top: 64,
                    child: InkWell(
                      onTap: () => _pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.42),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                // Photo dots + counter
                if (images.length > 1) ...[
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (idx) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          width: idx == _currentImageIndex ? 16 : 6,
                          height: 5,
                          decoration: BoxDecoration(
                            color: idx == _currentImageIndex
                                ? Colors.white
                                : Colors.white.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_outlined,
                              size: 11, color: Colors.white),
                          const SizedBox(width: 3),
                          Text(
                            '${_currentImageIndex + 1}/${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // 2. Details Section (matching GroundCard)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Rating
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          academy.name,
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            academy.rating.toStringAsFixed(1),
                            style: AppTypography.bodySmall
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            ' (${academy.reviewCount})',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Sport, Environment & Playing Area Badges
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...academy.sports.take(2).map(
                            (sport) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(22),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: AppColors.primary.withAlpha(55)),
                              ),
                              child: Text(
                                sport,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: isIndoor
                              ? Colors.purple.withAlpha(20)
                              : Colors.teal.withAlpha(20),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isIndoor
                                ? Colors.purple.withAlpha(60)
                                : Colors.teal.withAlpha(60),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isIndoor
                                  ? Icons.roofing_rounded
                                  : Icons.wb_sunny_outlined,
                              size: 11,
                              color: isIndoor ? Colors.purple : Colors.teal,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              context.tr(environment),
                              style: AppTypography.caption.copyWith(
                                color: isIndoor ? Colors.purple : Colors.teal,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (areaText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border:
                                Border.all(color: Colors.amber.withAlpha(90)),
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
                                  areaText,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.clip,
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

                  // Location + Distance
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          formattedDist.isNotEmpty
                              ? '${academy.city} • $formattedDist'
                              : '${academy.address}, ${academy.city}',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: AppTypography.caption.copyWith(
                            color: const Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Timing
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        context.tr('Timing: {time}', {'time': timingText}),
                        style: AppTypography.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),

                  // Facilities (up to 3)
                  if (displayFacilities.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: displayFacilities
                          .map(
                            (fac) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 13,
                                  color: Color(0xFF16A34A),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  fac,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1),
                  ),

                  // Bottom Footer: Price + Directions + Join (matching GroundCard)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '₹${academy.startingPrice.toInt()}/month',
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            Text(
                              context.tr('onwards'),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          DirectionsLauncher.launchDirections(
                            destinationLat: academy.latitude,
                            destinationLng: academy.longitude,
                            destinationTitle: academy.name,
                            destinationAddress:
                                '${academy.address}, ${academy.city}',
                          );
                        },
                        icon: const Icon(Icons.directions, size: 14),
                        label: Text(
                          context.tr('Directions'),
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.push('/academy/${academy.id}'),
                        icon: const Icon(Icons.school_outlined, size: 14),
                        label: Text(
                          context.tr('Join'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          visualDensity: VisualDensity.compact,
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
