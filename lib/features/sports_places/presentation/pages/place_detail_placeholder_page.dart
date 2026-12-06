import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';

class PlaceDetailPage extends StatelessWidget {
  final String placeId;
  final SportsPlace? place;

  const PlaceDetailPage({
    super.key,
    required this.placeId,
    this.place,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = place;

    return Scaffold(
      appBar: AppBar(
        title: Text(p?.name ?? context.tr('Facility Overview')),
      ),
      body: p == null
          ? Center(
              child: Padding(
                padding: AppSpacing.insetAllLg,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.place_rounded,
                        size: 56, color: AppColors.primary),
                    AppSpacing.gapMd,
                    Text(
                      context.tr('Facility details unavailable'),
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.gapSm,
                    AppButton(
                      text: context.tr('Go Back'),
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: AppSpacing.insetAllMd,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (p.isVerified)
                            const Icon(Icons.verified_rounded,
                                color: AppColors.primary, size: 22),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              [p.address, p.city, p.state]
                                  .where((s) => s.trim().isNotEmpty)
                                  .join(', '),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapMd,
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.warning, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            '${p.rating} (${p.reviewCount})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (p.distanceInKm != null) ...[
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${DistanceCalculator.formatDistance(p.distanceInKm!)} away',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (p.sports.isNotEmpty) ...[
                        AppSpacing.gapMd,
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: p.sports
                              .map((s) => Chip(label: Text(s)))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.gapMd,
                AppButton(
                  text: context.tr('Directions'),
                  prefixIcon: const Icon(Icons.directions_rounded, size: 18),
                  onPressed: () {
                    DirectionsLauncher.launchDirections(
                      destinationLat: p.latitude,
                      destinationLng: p.longitude,
                      destinationTitle: p.name,
                    );
                  },
                ),
                if (p.type == PlaceType.ground ||
                    p.type == PlaceType.academy ||
                    p.type == PlaceType.coach) ...[
                  AppSpacing.gapSm,
                  AppButton(
                    text: context.tr('Open Full Profile'),
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      switch (p.type) {
                        case PlaceType.ground:
                          context.push('/grounds/${p.id}');
                          break;
                        case PlaceType.academy:
                          context.push('/academies/${p.id}');
                          break;
                        case PlaceType.coach:
                          context.push('/coaches/${p.id}');
                          break;
                        case PlaceType.all:
                          break;
                      }
                    },
                  ),
                ],
              ],
            ),
    );
  }
}
