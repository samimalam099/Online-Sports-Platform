import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';

import '../../../../core/localization/app_localizations.dart';
class PlaceCardWidget extends StatelessWidget {
  final SportsPlace place;
  final VoidCallback? onTap;

  const PlaceCardWidget({
    super.key,
    required this.place,
    this.onTap,
  });

  IconData get _icon {
    switch (place.type) {
      case PlaceType.academy:
        return Icons.school_rounded;
      case PlaceType.ground:
        return Icons.stadium_rounded;
      case PlaceType.coach:
        return Icons.sports_rounded;
      case PlaceType.all:
        return Icons.place_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formattedDist = place.distanceInKm != null
        ? DistanceCalculator.formatDistance(place.distanceInKm!)
        : 'Nearby';

    return AppCard(
      onTap: onTap ?? () => context.push('/place/${place.id}', extra: place),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.insetAllSm,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(_icon, color: AppColors.primary, size: 24),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (place.isVerified) ...[
                          AppSpacing.gapXs,
                          const Icon(Icons.verified_rounded,
                              color: AppColors.primary, size: 18),
                        ],
                      ],
                    ),
                    AppSpacing.gapXs,
                    Text(
                      '${place.address}, ${place.city}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Rating Badge
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.warning, size: 18),
                  AppSpacing.gapXs,
                  Text(
                    '${place.rating} (${place.reviewCount})',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              // Distance Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.navigation_rounded,
                        size: 14, color: AppColors.primary),
                    AppSpacing.gapXs,
                    Text(
                      context.tr('{formattedDist} away', {'formattedDist': '$formattedDist'}),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: context.tr('View Details'),
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.push('/place/${place.id}', extra: place),
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: AppButton(
                  text: context.tr('Directions'),
                  prefixIcon: const Icon(Icons.directions_rounded, size: 18),
                  onPressed: () {
                    DirectionsLauncher.launchDirections(
                      destinationLat: place.latitude,
                      destinationLng: place.longitude,
                      destinationTitle: place.name,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
