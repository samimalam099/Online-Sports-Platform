import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';

class OrganizerDashboardPage extends ConsumerWidget {
  const OrganizerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Organizer Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: 'Switch Workspace',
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tournament Director Workspace',
                          style: AppTypography.h2),
                      Text('Create & Manage Competitive Leagues & Knockouts',
                          style: AppTypography.caption),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            Text('Tournament Summary', style: AppTypography.h2),
            AppSpacing.gapSm,

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildStatCard('Active Tournaments', '2 Tournaments',
                    Icons.emoji_events_rounded, Colors.teal),
                _buildStatCard('Registered Teams', '16 Teams',
                    Icons.groups_rounded, Colors.blue),
                _buildStatCard('Upcoming Matches', '8 Matches',
                    Icons.sports_cricket_rounded, Colors.orange),
                _buildStatCard('Completed Matches', '12 Matches',
                    Icons.check_circle_rounded, Colors.green),
              ],
            ),
            AppSpacing.gapLg,

            Text('Organizer Operations', style: AppTypography.h2),
            AppSpacing.gapSm,

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () =>
                      context.push(AppRoutes.organizerCreateTournament),
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Tournament'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.organizerFixtures),
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: const Text('Generate & View Fixtures'),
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
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            AppSpacing.gapSm,
            Text(value, style: AppTypography.h1),
            Text(title, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}
