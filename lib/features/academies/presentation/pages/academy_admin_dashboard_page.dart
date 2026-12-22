import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../providers/academy_management_providers.dart';
import '../../../notifications/domain/entities/notification_enums.dart';
import '../../../partner_dashboards/presentation/widgets/partner_notification_bell.dart';

import '../../../../core/localization/app_localizations.dart';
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
        title: Text(context.tr('Academy Owner & Admin Portal')),
        actions: [
          // Live Wallet Pill (Connected to Backend)
          Consumer(
            builder: (context, ref, _) {
              final walletAsync = ref.watch(userWalletProvider);
              final balanceStr = walletAsync.when(
                data: (w) {
                  final b = w.balance;
                  return '₹${b % 1 == 0 ? b.toInt().toString() : b.toStringAsFixed(2)}';
                },
                loading: () => '...',
                error: (_, __) => '₹0',
              );

              return InkWell(
                onTap: () => context.push(AppRoutes.wallet),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryGreen.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 15,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        balanceStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          PartnerNotificationBell(
  title: context.tr('Academy Notifications'),
  allowedCategories: const {
    NotificationCategory.academy,
    NotificationCategory.coach,
  },
),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Academy Performance Analytics'),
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
              error: (err, _) => Text(context.tr('Error loading analytics: {err}', {'err': '$err'})),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Active Academy Batches'), style: AppTypography.heading3),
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
              error: (err, _) => Text(context.tr('Error loading batches: {err}', {'err': '$err'})),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Recent Announcements'), style: AppTypography.heading3),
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
              error: (err, _) => Text(context.tr('Error loading announcements: {err}', {'err': '$err'})),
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
