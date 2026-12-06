import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/academy_entity.dart';
import '../providers/favorite_academies_provider.dart';
import '../../../../core/utils/image_url_helper.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyCard extends ConsumerWidget {
  final AcademyEntity academy;

  const AcademyCard({
    super.key,
    required this.academy,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorites = ref.watch(favoriteAcademiesProvider);
    final isFav = favorites.contains(academy.id);
    final formattedDist = academy.distanceInKm != null
        ? DistanceCalculator.formatDistance(academy.distanceInKm!)
        : 'Nearby';

    return AppCard(
      onTap: () => context.push('/academy/${academy.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (academy.coverImage.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Image.network(
                  ImageUrlHelper.normalize(academy.coverImage),
                  fit: BoxFit.cover,
                  cacheWidth: 500,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            AppSpacing.gapSm,
          ],
          // Top Row: Academy Name, Verified Badge, Favorite Button
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        academy.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (academy.isVerified) ...[
                      AppSpacing.gapXs,
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.error : AppColors.darkTextMuted,
                  size: 22,
                ),
                onPressed: () {
                  ref
                      .read(favoriteAcademiesProvider.notifier)
                      .toggleFavorite(academy.id);
                },
              ),
            ],
          ),
          AppSpacing.gapXs,

          // Rating & Distance Row
          Row(
            children: [
              const Icon(Icons.star_rounded,
                  color: AppColors.warning, size: 18),
              AppSpacing.gapXs,
              Text(
                context.tr('{rating} ({reviewCount} reviews)', {'rating': '${academy.rating}', 'reviewCount': '${academy.reviewCount}'}),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(' • '),
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.primary),
              AppSpacing.gapXs,
              Text(
                formattedDist,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,

          // Address & City
          Text(
            '${academy.address}, ${academy.city}',
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.gapSm,

          // Sports Offered Chips
          Wrap(
            spacing: 6,
            children: academy.sports.map((sport) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  sport,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              );
            }).toList(),
          ),
          AppSpacing.gapMd,

          // Price & View Details Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Starts from'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.darkTextMuted,
                    ),
                  ),
                  Text(
                    context.tr('₹{toInt}/month', {'toInt': '${academy.startingPrice.toInt()}'}),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      DirectionsLauncher.launchDirections(
                        destinationLat: academy.latitude,
                        destinationLng: academy.longitude,
                        destinationTitle: academy.name,
                        destinationAddress: '${academy.address}, ${academy.city}',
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
                  const SizedBox(width: 8),
                  AppButton(
                    text: context.tr('View'),
                    variant: AppButtonVariant.primary,
                    onPressed: () => context.push('/academy/${academy.id}'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
