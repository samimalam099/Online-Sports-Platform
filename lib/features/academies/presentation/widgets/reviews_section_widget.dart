import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/academy_review.dart';

import '../../../../core/localization/app_localizations.dart';
class ReviewsSectionWidget extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final List<AcademyReview> reviews;

  const ReviewsSectionWidget({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overall Rating Summary Header
        Row(
          children: [
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    rating.toStringAsFixed(1),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.warning,
                    ),
                  ),
                  Row(
                    children: List.generate(5, (index) {
                      return const Icon(Icons.star_rounded,
                          color: AppColors.warning, size: 16);
                    }),
                  ),
                  Text(
                    context.tr('{reviewCount} reviews', {'reviewCount': '$reviewCount'}),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            // Quick Category Rating Indicators
            Expanded(
              child: Column(
                children: [
                  _buildCategoryBar('Coaching', 0.95),
                  _buildCategoryBar('Facilities', 0.90),
                  _buildCategoryBar('Cleanliness', 0.92),
                  _buildCategoryBar('Value', 0.88),
                ],
              ),
            ),
          ],
        ),
        AppSpacing.gapLg,

        // Reviews List
        if (reviews.isEmpty)
          Text(context.tr('No reviews yet. Be the first to leave a review!'))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reviews.length,
            separatorBuilder: (_, __) => const Divider(height: 24),
            itemBuilder: (ctx, i) {
              final review = reviews[i];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primary.withAlpha(30),
                            child: Text(
                              review.userName[0].toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          AppSpacing.gapSm,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    review.userName,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (review.isVerifiedBooking) ...[
                                    AppSpacing.gapXs,
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withAlpha(20),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        ctx.tr('Verified Student'),
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Row(
                                children: List.generate(5, (idx) {
                                  return Icon(
                                    idx < review.rating
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: AppColors.warning,
                                    size: 14,
                                  );
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        ctx.tr('5d ago'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Text(
                    review.comment,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildCategoryBar(String label, double fillPercent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: const TextStyle(fontSize: 11)),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: fillPercent,
              backgroundColor: AppColors.darkBorder,
              color: AppColors.primary,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}
