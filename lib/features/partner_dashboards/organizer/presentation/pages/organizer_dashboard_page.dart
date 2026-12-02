import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';

import '../../../../../core/utils/navigation_utils.dart';

import '../../../../../core/localization/app_localizations.dart';
class OrganizerDashboardPage extends ConsumerWidget {
  const OrganizerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.workspaceSelection),
        title: Text(context.tr('Tournament Organizer Dashboard')),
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
                color: Colors.teal.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.teal.withAlpha(50)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.teal,
                    child:
                        Icon(Icons.emoji_events_rounded, color: Colors.white),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Tournament Director Workspace'),
                          style: AppTypography.h2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(context.tr('Manage tournaments, fixtures & official scores'),
                            style: AppTypography.bodySmall,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            // Quick Actions & Metrics Overview
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard(
                  title: context.tr('Active Tournaments'),
                  value: '8',
                  icon: Icons.emoji_events_outlined,
                  color: Colors.teal,
                  onTap: () => context.push(AppRoutes.tournaments),
                ),
                _buildStatCard(
                  title: context.tr('Upcoming Matches'),
                  value: '12',
                  icon: Icons.event,
                  color: Colors.blue,
                  onTap: () => context.push('/tournament/t_101/fixtures'),
                ),
                _buildStatCard(
                  title: context.tr('Registered Teams'),
                  value: '32',
                  icon: Icons.groups_outlined,
                  color: Colors.orange,
                  onTap: () => context.push('/tournament/t_101/teams'),
                ),
                _buildStatCard(
                  title: context.tr('Fixtures Generated'),
                  value: '18',
                  icon: Icons.account_tree_outlined,
                  color: Colors.purple,
                  onTap: () => context.push(AppRoutes.organizerFixtures),
                ),
              ],
            ),
            AppSpacing.gapLg,

            // Action Shortcuts
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: () =>
                      context.push(AppRoutes.organizerCreateTournament),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: Text(context.tr('Create New Tournament')),
                ),
                AppSpacing.gapSm,
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.organizerFixtures),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: Text(context.tr('Generate & Manage Fixtures')),
                ),
                AppSpacing.gapSm,
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.push('/tournament/t_101/teams'),
                  icon: const Icon(Icons.groups_rounded),
                  label: Text(context.tr('View Team Registrations & Player Details')),
                ),
                AppSpacing.gapSm,
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.push(AppRoutes.groundAdd),
                  icon: const Icon(Icons.add_location_alt_rounded),
                  label: Text(context.tr('Register Ground / Turf Venue')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.insetAllSm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 20),
                  Icon(Icons.open_in_new_rounded,
                      size: 14, color: Colors.grey.shade400),
                ],
              ),
              const SizedBox(height: 2),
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
      ),
    );
  }
}
