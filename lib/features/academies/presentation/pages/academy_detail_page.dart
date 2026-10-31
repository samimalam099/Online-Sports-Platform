import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/directions_launcher.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../providers/academy_providers.dart';
import '../providers/favorite_academies_provider.dart';
import '../widgets/academy_practice_slots_widget.dart';
import '../widgets/batch_card_widget.dart';
import '../widgets/pricing_plan_card.dart';
import '../widgets/reviews_section_widget.dart';
import '../../../../core/utils/image_url_helper.dart';

class AcademyDetailPage extends ConsumerWidget {
  final String academyId;

  const AcademyDetailPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final academyAsync = ref.watch(academyDetailProvider(academyId));
    final favorites = ref.watch(favoriteAcademiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academy Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Academy link copied to clipboard.')),
              );
            },
          ),
          IconButton(
            icon: Icon(
              favorites.contains(academyId)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: favorites.contains(academyId) ? AppColors.error : null,
            ),
            onPressed: () {
              ref
                  .read(favoriteAcademiesProvider.notifier)
                  .toggleFavorite(academyId);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: academyAsync.when(
          data: (academy) {
            if (academy == null) {
              return const AppErrorView(message: 'Academy not found.');
            }

            return SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover Image Header Card (Carousel if multiple images)
                  Container(
                    height: 200,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(30),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        if (academy.gallery.length > 1)
                          PageView.builder(
                            itemCount: academy.gallery.length,
                            itemBuilder: (ctx, i) {
                              final imgUrl = academy.gallery[i];
                              return Image.network(
                                ImageUrlHelper.normalize(imgUrl),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.school_rounded, size: 80, color: AppColors.primary),
                                ),
                              );
                            },
                          )
                        else if (academy.coverImage.isNotEmpty)
                          Image.network(
                            ImageUrlHelper.normalize(academy.coverImage),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.school_rounded, size: 80, color: AppColors.primary),
                            ),
                          )
                        else
                          const Center(
                            child: Icon(Icons.school_rounded, size: 80, color: AppColors.primary),
                          ),
                        if (academy.isVerified)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified_rounded,
                                      size: 16,
                                      color: AppColors.darkBackground),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified Academy',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBackground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (academy.gallery.length > 1)
                          Positioned(
                            bottom: 10,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(160),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.photo_library_rounded, size: 12, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${academy.gallery.length} photos',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  AppSpacing.gapMd,

                  // Name & Rating Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          academy.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.warning, size: 22),
                          AppSpacing.gapXs,
                          Text(
                            academy.rating.toStringAsFixed(1),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' (${academy.reviewCount})',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  AppSpacing.gapXs,

                  Text(
                    '${academy.address}, ${academy.city}, ${academy.state} • Est. ${academy.establishedYear}',
                    style: theme.textTheme.bodySmall,
                  ),
                  AppSpacing.gapLg,

                  // Sports Offered Badges
                  Text('Sports Offered',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: academy.sports.map((sport) {
                      return Chip(
                        avatar: const Icon(Icons.sports_rounded,
                            size: 18, color: AppColors.primary),
                        label: Text(sport),
                        backgroundColor: AppColors.primary.withAlpha(20),
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapLg,

                  // About Section
                  Text('About Academy',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  Text(
                    academy.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                  AppSpacing.gapLg,

                  // Available Batches & Schedule Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Available Batches',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(
                        '${academy.batches.length} active',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  if (academy.batches.isEmpty)
                    const Text('This academy currently has no open batches.')
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: academy.batches.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          BatchCardWidget(batch: academy.batches[i]),
                    ),
                  AppSpacing.gapLg,

                  // Pricing Plans
                  Text('Membership & Fees',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: academy.pricingPlans.length,
                    separatorBuilder: (_, __) => AppSpacing.gapSm,
                    itemBuilder: (ctx, i) =>
                        PricingPlanCard(plan: academy.pricingPlans[i]),
                  ),
                  AppSpacing.gapLg,

                  // Enrollment Month & Practice Slots Section
                  AcademyPracticeSlotsWidget(
                    academyId: academy.id,
                    baseMonthlyFee: academy.startingPrice,
                  ),
                  AppSpacing.gapLg,

                  // Facilities Grid
                  Text('Facilities & Amenities',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: academy.facilities.map((fac) {
                      return Chip(
                        avatar: const Icon(Icons.check_circle_outline_rounded,
                            size: 16, color: AppColors.primary),
                        label: Text(fac.name),
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapLg,

                  // Photo Gallery Section if multiple images
                  if (academy.gallery.length > 1) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Photo Gallery',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          '${academy.gallery.length} photos',
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: academy.gallery.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) {
                          final photoUrl = academy.gallery[i];
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 140,
                              height: 110,
                              color: AppColors.primary.withAlpha(20),
                              child: Image.network(
                                ImageUrlHelper.normalize(photoUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    AppSpacing.gapLg,
                  ],

                  // Coaches Preview Section
                  Text('Coaching Staff',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  Column(
                    children: academy.coachNames.map((coach) {
                      return AppCard(
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.primary,
                              child: Icon(Icons.person_rounded,
                                  color: AppColors.darkBackground),
                            ),
                            AppSpacing.gapMd,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    coach,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const Text('Certified Senior Trainer • ⭐ 4.8',
                                      style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapLg,

                  // Ratings & Verified Reviews
                  Text('Ratings & Reviews',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  ReviewsSectionWidget(
                    rating: academy.rating,
                    reviewCount: academy.reviewCount,
                    reviews: academy.reviews,
                  ),
                  AppSpacing.gapLg,

                  // Map Location & Directions
                  Text('Academy Location',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                color: AppColors.primary, size: 24),
                            AppSpacing.gapSm,
                            Expanded(
                              child: Text(
                                '${academy.address}, ${academy.city}, ${academy.state}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.gapMd,
                        AppButton(
                          text: 'Get Directions',
                          prefixIcon:
                              const Icon(Icons.directions_rounded, size: 18),
                          onPressed: () {
                            DirectionsLauncher.launchDirections(
                              destinationLat: academy.latitude,
                              destinationLng: academy.longitude,
                              destinationTitle: academy.name,
                              destinationAddress: '${academy.address}, ${academy.city}, ${academy.state}',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Contact Actions (Email, Website)
                  if (academy.contactEmail != null || academy.website != null)
                    Row(
                      children: [
                        if (academy.contactEmail != null) ...[
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.email_rounded, size: 18),
                              label: const Text('Email'),
                              onPressed: () {
                                launchUrl(
                                    Uri.parse('mailto:${academy.contactEmail}'));
                              },
                            ),
                          ),
                          if (academy.website != null) AppSpacing.gapSm,
                        ],
                        if (academy.website != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.language_rounded, size: 18),
                              label: const Text('Website'),
                              onPressed: () {
                                launchUrl(Uri.parse(academy.website!));
                              },
                            ),
                          ),
                      ],
                    ),
                  AppSpacing.gapLg,
                ],
              ),
            );
          },
          loading: () =>
              const AppLoading(message: 'Loading academy details...'),
          error: (err, _) => AppErrorView(message: err.toString()),
        ),
      ),
    );
  }
}
