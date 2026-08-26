import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/venue_management_providers.dart';

class VenueOwnerDashboardPage extends ConsumerWidget {
  const VenueOwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const ownerId = 'owner_101';
    const venueId = 'venue_101';

    final profileAsync = ref.watch(venueOwnerProfileProvider(ownerId));
    final analyticsAsync = ref.watch(venueAnalyticsMetricsProvider(venueId));
    final slotsAsync = ref.watch(venueSlotsProvider(venueId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ground Owner Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            profileAsync.when(
              data: (profile) {
                return Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              profile.businessName,
                              style: AppTypography.heading3
                                  .copyWith(color: Colors.white),
                            ),
                            const Chip(
                              label: Text('VERIFIED OWNER'),
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        AppSpacing.gapXs,
                        Text('Contact: ${profile.contact}',
                            style: AppTypography.caption
                                .copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading owner profile: $err'),
            ),
            AppSpacing.gapLg,
            Text('Venue Performance & Analytics',
                style: AppTypography.heading3),
            AppSpacing.gapSm,
            analyticsAsync.when(
              data: (analytics) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: AppSpacing.insetAllMd,
                              child: Column(
                                children: [
                                  Text(
                                      '${(analytics.occupancyRate * 100).toInt()}%',
                                      style: AppTypography.heading2),
                                  Text('Occupancy Rate',
                                      style: AppTypography.caption),
                                ],
                              ),
                            ),
                          ),
                        ),
                        AppSpacing.gapSm,
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: AppSpacing.insetAllMd,
                              child: Column(
                                children: [
                                  Text('₹${analytics.grossRevenue.toInt()}',
                                      style: AppTypography.heading2),
                                  Text('Gross Revenue',
                                      style: AppTypography.caption),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.analytics_rounded,
                            color: AppColors.primary),
                        title: Text('Popular Hours: ${analytics.popularHours}'),
                        subtitle:
                            Text('Top Sports: ${analytics.popularSports}'),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading analytics: $err'),
            ),
            AppSpacing.gapLg,
            Text('Slot Management & Maintenance Blocking',
                style: AppTypography.heading3),
            AppSpacing.gapSm,
            slotsAsync.when(
              data: (slots) {
                return Column(
                  children: slots.map((s) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.access_time_filled_rounded,
                            color: AppColors.primary),
                        title: Text('${s.startTime} - ${s.endTime}'),
                        subtitle: Text('Price: ₹${s.price.toInt()}'),
                        trailing: Chip(
                          label: Text(s.status.name.toUpperCase()),
                          backgroundColor: Colors.green.withAlpha(30),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading slots: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
