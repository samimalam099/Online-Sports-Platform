import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../core/utils/navigation_utils.dart';
import '../../../presentation/providers/partner_providers.dart';

class CoachDashboardPage extends ConsumerWidget {
  const CoachDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const coachId = 'coach_1';
    final earningsAsync = ref.watch(coachEarningsProvider(coachId));

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.workspaceSelection),
        title: const Text('Coach Operating Dashboard'),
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
                color: Colors.orange.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withAlpha(50)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Icon(Icons.person_rounded, color: Colors.white),
                  ),
                  AppSpacing.gapMd,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Coach Alex Vance', style: AppTypography.h2),
                      Text('Certified Tennis & Fitness Coach',
                          style: AppTypography.caption),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            Text('Coaching Summary', style: AppTypography.h2),
            AppSpacing.gapSm,

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildStatCard("Today's Sessions", '2 Sessions',
                    Icons.event_available_rounded, Colors.orange),
                _buildStatCard('Total Trainees', '18 Players',
                    Icons.groups_rounded, Colors.blue),
                _buildStatCard(
                    'Rating', '4.9 ★', Icons.star_rounded, Colors.amber),
                earningsAsync.when(
                  data: (e) => _buildStatCard(
                      'Net Earnings',
                      '₹${e.netAmount.toStringAsFixed(0)}',
                      Icons.payments_rounded,
                      Colors.green),
                  loading: () => _buildStatCard('Net Earnings', '...',
                      Icons.payments_rounded, Colors.green),
                  error: (_, __) => _buildStatCard('Net Earnings', '₹0',
                      Icons.payments_rounded, Colors.green),
                ),
              ],
            ),
            AppSpacing.gapLg,

            Text('Coach Operations', style: AppTypography.h2),
            AppSpacing.gapSm,

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.coachAvailability),
                  icon: const Icon(Icons.schedule_rounded),
                  label: const Text('Manage Availability'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.coachNotes),
                  icon: const Icon(Icons.note_alt_rounded),
                  label: const Text('Session Notes'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.coachEarnings),
                  icon: const Icon(Icons.payments_rounded),
                  label: const Text('Earnings & Settlements'),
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
        padding: AppSpacing.insetAllSm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppTypography.h2),
            ),
            Text(title,
                style: AppTypography.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
