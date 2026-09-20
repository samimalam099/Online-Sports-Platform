import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/rbac_models.dart';
import '../providers/admin_providers.dart';
import 'admin_ground_verification_page.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAdminAsync = ref.watch(currentAdminUserProvider);
    final metricsAsync = ref.watch(adminDashboardProvider);
    final authService = ref.watch(authorizationServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sports Platform Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(adminDashboardProvider);
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Sports Super Platform',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Administration Console',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),
            currentAdminAsync.when(
              data: (user) {
                return Column(
                  children: [
                    if (authService.hasPermission(user, Permission.usersRead))
                      ListTile(
                        leading: const Icon(Icons.people_rounded),
                        title: const Text('Users Management'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminUsers);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.academiesVerify))
                      ListTile(
                        leading: const Icon(Icons.verified_user_rounded),
                        title: const Text('Verification Center'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminVerification);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.reportsManage))
                      ListTile(
                        leading: const Icon(Icons.report_problem_rounded),
                        title: const Text('Report Center'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminReports);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.productsManage))
                      ListTile(
                        leading: const Icon(Icons.storefront_rounded),
                        title: const Text('Marketplace Admin'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminMarketplace);
                        },
                      ),
                    if (authService.hasPermission(user, Permission.auditRead))
                      ListTile(
                        leading: const Icon(Icons.history_rounded),
                        title: const Text('Audit Logs'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminAuditLogs);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.analyticsRead))
                      ListTile(
                        leading: const Icon(Icons.analytics_rounded),
                        title: const Text('Analytics Dashboard'),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminAnalytics);
                        },
                      ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Profile Welcome Banner
            currentAdminAsync.when(
              data: (user) => Container(
                width: double.infinity,
                padding: AppSpacing.insetAllMd,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.admin_panel_settings_rounded,
                          color: Colors.white),
                    ),
                    AppSpacing.gapMd,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, ${user?.name ?? "Administrator"}',
                            style: AppTypography.h3),
                        Text(
                          'Roles: ${user?.roles.map((r) => r.name).join(", ") ?? "SuperAdmin"}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            AppSpacing.gapLg,

            Text('Platform Overview Metrics', style: AppTypography.h2),
            AppSpacing.gapSm,

            metricsAsync.when(
              data: (metrics) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 800
                        ? 4
                        : (constraints.maxWidth > 500 ? 2 : 1);
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      children: [
                        _buildMetricCard('Total Users', '${metrics.totalUsers}',
                            Icons.people_rounded, Colors.blue),
                        _buildMetricCard(
                            'Academies',
                            '${metrics.totalAcademies}',
                            Icons.school_rounded,
                            Colors.purple),
                        _buildMetricCard('Coaches', '${metrics.totalCoaches}',
                            Icons.person_rounded, Colors.orange),
                        _buildMetricCard(
                            'Venues / Grounds',
                            '${metrics.totalVenues}',
                            Icons.place_rounded,
                            Colors.teal),
                        _buildMetricCard(
                            'Tournaments',
                            '${metrics.totalTournaments}',
                            Icons.emoji_events_rounded,
                            Colors.indigo),
                        _buildMetricCard('Orders', '${metrics.totalOrders}',
                            Icons.shopping_bag_rounded, Colors.deepOrange),
                        _buildMetricCard(
                            'Pending Verifications',
                            '${metrics.pendingVerifications}',
                            Icons.verified_user_rounded,
                            Colors.amber),
                        _buildMetricCard(
                            'Open Reports',
                            '${metrics.openReports}',
                            Icons.report_problem_rounded,
                            Colors.red),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading metrics: $err')),
            ),
            AppSpacing.gapLg,

            Text('Management Modules', style: AppTypography.h2),
            AppSpacing.gapSm,

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminUsers),
                  icon: const Icon(Icons.people_rounded),
                  label: const Text('Users Management'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminVerification),
                  icon: const Icon(Icons.verified_user_rounded),
                  label: const Text('Verification Queue'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminGroundVerificationPage()),
                    );
                  },
                  icon: const Icon(Icons.sports_soccer_rounded),
                  label: const Text('Ground Verification Requests'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminReports),
                  icon: const Icon(Icons.report_problem_rounded),
                  label: const Text('Report Center'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminMarketplace),
                  icon: const Icon(Icons.storefront_rounded),
                  label: const Text('Marketplace Admin'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminAuditLogs),
                  icon: const Icon(Icons.history_rounded),
                  label: const Text('Audit Logs'),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminAnalytics),
                  icon: const Icon(Icons.analytics_rounded),
                  label: const Text('Analytics'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(title,
                        style: AppTypography.caption,
                        overflow: TextOverflow.ellipsis)),
              ],
            ),
            AppSpacing.gapSm,
            Text(value, style: AppTypography.h1),
          ],
        ),
      ),
    );
  }
}
