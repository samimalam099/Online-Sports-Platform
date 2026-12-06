import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';
import '../widgets/report_coach_dialog.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachDetailPage extends ConsumerWidget {
  final String coachId;

  const CoachDetailPage({super.key, required this.coachId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachAsync = ref.watch(coachDetailsProvider(coachId));
    final reviewsAsync = ref.watch(coachReviewsProvider(coachId));
    final favorites = ref.watch(favoriteCoachesProvider);

    return Scaffold(
      body: coachAsync.when(
        data: (coach) {
          if (coach == null) {
            return Center(child: Text(context.tr('Coach profile not found.')));
          }

          final isFav = favorites.contains(coach.id);

          return CustomScrollView(
            slivers: [
              // Header Sliver
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                actions: [
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                    ),
                    onPressed: () {
                      ref
                          .read(favoriteCoachesProvider.notifier)
                          .toggleFavorite(coach.id);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(context.tr('Sharing profile link for {name}', {'name': '${coach.name}'}))),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.flag_outlined),
                    tooltip: context.tr('Report Profile'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => ReportCoachDialog(
                          coachId: coach.id,
                          coachName: coach.name,
                        ),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      (coach.profileImage.startsWith('http://') ||
                              coach.profileImage.startsWith('https://'))
                          ? Image.network(
                              coach.profileImage,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.surfaceContainerHigh,
                              ),
                            )
                          : Container(
                              color: AppColors.surfaceContainerHigh,
                              child: const Icon(Icons.person,
                                  size: 80, color: Colors.white54),
                            ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  coach.name,
                                  style: AppTypography.h1.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (coach.isVerified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      context.tr('✓ VERIFIED'),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${coach.sports.map((s) => s.toUpperCase()).join(' • ')} COACH',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Profile Content Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Stats Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem('⭐ ${coach.rating.toStringAsFixed(1)}',
                              '${coach.reviewCount} reviews'),
                          _buildStatItem(
                              '${coach.experienceYears}+ Yrs', 'Experience'),
                          _buildStatItem(coach.city, 'Location'),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),

                      // About & Philosophy
                      Text(context.tr('About Coach'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(coach.bio, style: AppTypography.bodyMedium),
                      const SizedBox(height: AppSpacing.md),

                      Text(context.tr('Coaching Philosophy'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: AppSpacing.insetAllMd,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Text(
                          '"${coach.coachingPhilosophy}"',
                          style: AppTypography.bodyMedium.copyWith(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Qualifications
                      Text(context.tr('Qualifications & Certifications'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      ...coach.qualifications.map((q) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.card_membership,
                                  color: AppColors.primary),
                              title: Text(q.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              subtitle: Text('${q.issuer} • ${q.year}'),
                              trailing: q.verificationStatus ==
                                      VerificationStatus.verified
                                  ? const Icon(Icons.check_circle,
                                      color: AppColors.success, size: 18)
                                  : null,
                            ),
                          )),
                      const SizedBox(height: AppSpacing.md),

                      // Experience History
                      Text(context.tr('Coaching Experience'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      ...coach.experiences.map((exp) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.work_outline,
                                color: AppColors.textSecondary),
                            title: Text(exp.role,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text(
                                '${exp.organization} (${exp.startDate} - ${exp.endDate ?? "Present"})\n${exp.description}'),
                          )),
                      const SizedBox(height: AppSpacing.md),

                      // Academy Associations
                      if (coach.academyAssociations.isNotEmpty) ...[
                        Text(context.tr('Academy Associations'),
                            style: AppTypography.h3
                                .copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.xs),
                        ...coach.academyAssociations.map((assoc) => Chip(
                              avatar: const Icon(Icons.business, size: 16),
                              label:
                                  Text('${assoc.academyName} (${assoc.role})'),
                            )),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      // Specializations & Languages
                      Text(context.tr('Specializations'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: coach.specializations
                            .map((spec) => Chip(label: Text(spec)))
                            .toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      Text(context.tr('Languages Spoken'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(coach.languages.join(', '),
                          style: AppTypography.bodyMedium),
                      const SizedBox(height: AppSpacing.lg),

                      // Pricing Plans Overview
                      Text(context.tr('Pricing Plans'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      ...coach.pricingPlans.map((plan) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: AppSpacing.insetAllMd,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(plan.coachingType.displayName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(
                                          context.tr('{durationInMinutes} mins • {description}', {'durationInMinutes': '${plan.durationInMinutes}', 'description': '${plan.description}'}),
                                          style: AppTypography.caption,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                Text(
                                  CoachBookingPriceCalculator
                                      .formatPaiseToRupees(plan.priceInPaise),
                                  style: AppTypography.h3.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: AppSpacing.lg),

                      // Reviews & Ratings Breakdown
                      Text(context.tr('Ratings & Reviews'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.xs),
                      reviewsAsync.when(
                        data: (reviews) => Column(
                          children: reviews
                              .map((r) => Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: Padding(
                                      padding: AppSpacing.insetAllMd,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(r.userName,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star,
                                                      size: 14,
                                                      color: Colors.amber),
                                                  const SizedBox(width: 2),
                                                  Text(r.rating
                                                      .toStringAsFixed(1)),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(r.comment,
                                              style: AppTypography.bodySmall),
                                        ],
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const SizedBox(),
                      ),

                      const SizedBox(
                          height: 80), // Padding for sticky bottom button
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
      bottomSheet: coachAsync.asData?.value == null
          ? null
          : Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    context.push('/coach/$coachId/book');
                  },
                  child: Text(context.tr('Book Coach Now'),
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ),
    );
  }

  Widget _buildStatItem(String mainText, String subText) {
    return Column(
      children: [
        Text(mainText,
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(subText, style: AppTypography.caption),
      ],
    );
  }
}
