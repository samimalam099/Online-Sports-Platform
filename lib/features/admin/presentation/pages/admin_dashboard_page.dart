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
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../organizer/domain/entities/organizer_dashboard_data.dart';
import '../../../organizer/presentation/widgets/registration_details_modal.dart';
import '../../../organizer/presentation/widgets/pending_action_card.dart';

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
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
                  onPressed: () => _showAdminRegistrationsModal(context, ref),
                  icon: const Icon(Icons.app_registration_rounded),
                  label: const Text('Tournaments & Registrations'),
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

  void _showAdminRegistrationsModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(100),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(Icons.app_registration_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'All Tournament Registrations',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Inspect player rosters, captain contact details, and approve/reject registrations.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),

                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: ref.read(tournamentRemoteDataSourceProvider).getOrganizerPendingRegistrations(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error loading registrations: ${snapshot.error}'));
                      }
                      final registrations = snapshot.data ?? [];
                      if (registrations.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox_rounded, size: 48, color: Colors.grey),
                              SizedBox(height: 12),
                              Text('No tournament registrations found across the platform.'),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: registrations.length,
                        itemBuilder: (ctx, index) {
                          final reg = registrations[index];
                          final team = reg['team'] is Map ? reg['team'] as Map : {};
                          final tourn = reg['tournament'] is Map ? reg['tournament'] as Map : {};
                          final teamName = (team['name'] ?? reg['teamName'] ?? 'Registered Team').toString();
                          final tournTitle = (tourn['name'] ?? 'Tournament').toString();
                          final status = (reg['status'] ?? 'PENDING').toString();
                          final regId = (reg['id'] ?? '').toString();
                          final tId = (reg['tournamentId'] ?? '').toString();
                          final captName = reg['captainName']?.toString() ?? team['captainName']?.toString() ?? 'Captain';
                          final captMobile = reg['captainMobile']?.toString() ?? team['captainMobile']?.toString() ?? team['mobileNumber']?.toString();

                          List<Map<String, dynamic>> rosterList = [];
                          if (reg['rosterDetails'] is List) {
                            rosterList = (reg['rosterDetails'] as List)
                                .whereType<Map>()
                                .map((m) => Map<String, dynamic>.from(m))
                                .toList();
                          } else if (team['rosterDetails'] is List) {
                            rosterList = (team['rosterDetails'] as List)
                                .whereType<Map>()
                                .map((m) => Map<String, dynamic>.from(m))
                                .toList();
                          }

                          final item = PendingActionItem(
                            id: regId,
                            tournamentId: tId,
                            title: 'Team Registration: $teamName',
                            subtitle: 'Event: $tournTitle • Status: $status',
                            category: 'Team Registration',
                            actionLabel: status == 'APPROVED' ? 'Approved ✓' : 'Approve Team',
                            isApproved: status == 'APPROVED',
                            teamName: teamName,
                            tournamentName: tournTitle,
                            captainName: captName,
                            captainMobile: captMobile,
                            rosterPlayers: rosterList,
                          );

                          return PendingActionCard(
                            title: item.title,
                            subtitle: item.subtitle,
                            category: item.category,
                            actionLabel: item.actionLabel,
                            isApproved: item.isApproved,
                            onViewDetails: () {
                              RegistrationDetailsModal.show(
                                context,
                                item: item,
                                onApprove: () async {
                                  try {
                                    await ref.read(tournamentRemoteDataSourceProvider).updateRegistrationStatus(
                                      tournamentId: tId,
                                      registrationId: regId,
                                      status: 'APPROVED',
                                    );
                                    if (!context.mounted) return;
                                    Navigator.pop(ctx);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Registration approved!'), backgroundColor: AppColors.primaryGreen),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                                    );
                                  }
                                },
                                onReject: () async {
                                  try {
                                    await ref.read(tournamentRemoteDataSourceProvider).updateRegistrationStatus(
                                      tournamentId: tId,
                                      registrationId: regId,
                                      status: 'REJECTED',
                                    );
                                    if (!context.mounted) return;
                                    Navigator.pop(ctx);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Registration rejected!'), backgroundColor: Colors.red),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                                    );
                                  }
                                },
                              );
                            },
                            onAction: () async {
                              if (tId.isNotEmpty) {
                                await ref.read(tournamentRemoteDataSourceProvider).updateRegistrationStatus(
                                  tournamentId: tId,
                                  registrationId: regId,
                                  status: 'APPROVED',
                                );
                                if (!context.mounted) return;
                                Navigator.pop(ctx);
                              }
                            },
                            onReject: () async {
                              if (tId.isNotEmpty) {
                                await ref.read(tournamentRemoteDataSourceProvider).updateRegistrationStatus(
                                  tournamentId: tId,
                                  registrationId: regId,
                                  status: 'REJECTED',
                                );
                                if (!context.mounted) return;
                                Navigator.pop(ctx);
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
