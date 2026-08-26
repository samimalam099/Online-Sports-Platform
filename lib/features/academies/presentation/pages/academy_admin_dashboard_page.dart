import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../providers/academy_management_providers.dart';

class AcademyAdminDashboardPage extends ConsumerWidget {
  const AcademyAdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final academyId = ref.watch(activeAcademyIdProvider);
    final analyticsAsync = ref.watch(academyAnalyticsProvider(academyId));
    final batchesAsync = ref.watch(academyBatchesProvider(academyId));
    final announcementsAsync =
        ref.watch(academyAnnouncementsProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academy Owner & Admin Portal'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Academy Performance Analytics',
                style: AppTypography.heading3),
            AppSpacing.gapSm,
            analyticsAsync.when(
              data: (analytics) {
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    _buildStatCard('Active Members',
                        '${analytics.activeMembers}', Icons.people_alt_rounded),
                    _buildStatCard(
                        'Attendance Rate',
                        '${(analytics.attendanceRate * 100).toStringAsFixed(0)}%',
                        Icons.fact_check_rounded),
                    _buildStatCard(
                        'Monthly Revenue',
                        '₹${analytics.grossRevenue.toStringAsFixed(0)}',
                        Icons.payments_rounded),
                    _buildStatCard(
                        'Retention Rate',
                        '${(analytics.retentionRate * 100).toStringAsFixed(0)}%',
                        Icons.auto_graph_rounded),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text('Error loading analytics: $err'),
            ),
            AppSpacing.gapLg,
            Text('Active Academy Batches', style: AppTypography.heading3),
            AppSpacing.gapSm,
            batchesAsync.when(
              data: (batches) {
                return Column(
                  children: batches.map<Widget>((AcademyBatch b) {
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child:
                              Icon(Icons.groups_rounded, color: Colors.white),
                        ),
                        title: Text(b.name),
                        subtitle: Text(
                            '${b.startTime} - ${b.endTime} • ${b.days.join(", ")}'),
                        trailing: Text(
                            '${b.capacity - b.availableSeats}/${b.capacity}',
                            style: AppTypography.subtitle1),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading batches: $err'),
            ),
            AppSpacing.gapLg,
            Text('Recent Announcements', style: AppTypography.heading3),
            AppSpacing.gapSm,
            announcementsAsync.when(
              data: (anns) {
                return Column(
                  children: anns.map<Widget>((AcademyAnnouncement a) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.campaign_rounded,
                            color: AppColors.primary),
                        title: Text(a.title),
                        subtitle: Text(a.content),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading announcements: $err'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            AppSpacing.gapXs,
            Text(title, style: AppTypography.caption),
            Text(value,
                style:
                    AppTypography.heading2.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
