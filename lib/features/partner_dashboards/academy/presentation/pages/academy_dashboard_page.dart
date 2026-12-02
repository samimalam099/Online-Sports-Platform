import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../core/utils/navigation_utils.dart';
import '../../../presentation/providers/partner_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class AcademyDashboardPage extends ConsumerWidget {
  const AcademyDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const academyId = 'acad_1';
    final membershipsAsync = ref.watch(academyMembershipsProvider(academyId));
    final batchesAsync = ref.watch(academyBatchesProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.workspaceSelection),
        title: Text(context.tr('Academy Operating Dashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: context.tr('Switch Workspace'),
            onPressed: () => context.push(AppRoutes.workspaceSelection),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              width: double.infinity,
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: Colors.purple.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.withAlpha(50)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.purple,
                    child: Icon(Icons.school_rounded, color: Colors.white),
                  ),
                  AppSpacing.gapMd,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Apex Sports Academy'), style: AppTypography.h2),
                      Text(context.tr('Academy Owner & Manager Workspace'),
                          style: AppTypography.caption),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            Text(context.tr('Academy Performance Summary'), style: AppTypography.h2),
            AppSpacing.gapSm,

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                membershipsAsync.when(
                  data: (m) => _buildStatCard('Enrolled Players', '${m.length}',
                      Icons.groups_rounded, Colors.purple),
                  loading: () => _buildStatCard('Enrolled Players', '...',
                      Icons.groups_rounded, Colors.purple),
                  error: (_, __) => _buildStatCard('Enrolled Players', '0',
                      Icons.groups_rounded, Colors.purple),
                ),
                batchesAsync.when(
                  data: (b) => _buildStatCard('Active Batches', '${b.length}',
                      Icons.class_rounded, Colors.blue),
                  loading: () => _buildStatCard('Active Batches', '...',
                      Icons.class_rounded, Colors.blue),
                  error: (_, __) => _buildStatCard(
                      'Active Batches', '0', Icons.class_rounded, Colors.blue),
                ),
                _buildStatCard("Today's Sessions", '4 Sessions',
                    Icons.event_available_rounded, Colors.orange),
                _buildStatCard('Attendance Today', '92%',
                    Icons.fact_check_rounded, Colors.green),
              ],
            ),
            AppSpacing.gapLg,

            Text(context.tr('Academy Operations'), style: AppTypography.h2),
            AppSpacing.gapSm,

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.academyPlayers),
                  icon: const Icon(Icons.people_rounded),
                  label: Text(context.tr('Players Roster')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.academyBatches),
                  icon: const Icon(Icons.class_rounded),
                  label: Text(context.tr('Training Batches')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.academyAttendance),
                  icon: const Icon(Icons.fact_check_rounded),
                  label: Text(context.tr('Mark Attendance')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppTypography.h2),
            ),
            Text(
              title,
              style: AppTypography.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
