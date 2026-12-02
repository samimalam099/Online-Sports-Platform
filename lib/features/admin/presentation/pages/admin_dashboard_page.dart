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
import '../../domain/entities/admin_user.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../sports/presentation/providers/sports_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAdminAsync = ref.watch(currentAdminUserProvider);
    final metricsAsync = ref.watch(adminDashboardProvider);
    final authService = ref.watch(authorizationServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Sports Platform Admin')),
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
            DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.tr('Sports Super Platform'),
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text(context.tr('Administration Console'),
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded),
              title: Text(context.tr('Dashboard')),
              onTap: () => Navigator.pop(context),
            ),
            currentAdminAsync.when(
              data: (user) {
                return Column(
                  children: [
                    if (authService.hasPermission(user, Permission.usersRead))
                      ListTile(
                        leading: const Icon(Icons.people_rounded),
                        title: Text(context.tr('Users Management')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminUsers);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.academiesVerify))
                      ListTile(
                        leading: const Icon(Icons.verified_user_rounded),
                        title: Text(context.tr('Verification Center')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminVerification);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.reportsManage))
                      ListTile(
                        leading: const Icon(Icons.report_problem_rounded),
                        title: Text(context.tr('Report Center')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminReports);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.productsManage))
                      ListTile(
                        leading: const Icon(Icons.storefront_rounded),
                        title: Text(context.tr('Marketplace Admin')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminMarketplace);
                        },
                      ),
                    if (authService.hasPermission(user, Permission.auditRead))
                      ListTile(
                        leading: const Icon(Icons.history_rounded),
                        title: Text(context.tr('Audit Logs')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminAuditLogs);
                        },
                      ),
                    if (authService.hasPermission(
                        user, Permission.analyticsRead))
                      ListTile(
                        leading: const Icon(Icons.analytics_rounded),
                        title: Text(context.tr('Analytics Dashboard')),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(AppRoutes.adminAnalytics);
                        },
                      ),
                    ListTile(
                      leading: const Icon(Icons.currency_rupee_rounded),
                      title: Text(context.tr('Refund & Claims Review')),
                      onTap: () {
                        Navigator.pop(context);
                        context.push(AppRoutes.adminRefunds);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.policy_rounded),
                      title: Text(context.tr('Policy Governance')),
                      onTap: () {
                        Navigator.pop(context);
                        context.push(AppRoutes.policies);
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
                          'Roles: ${user != null && user.roles.isNotEmpty ? user.roles.map((r) => r.name).join(", ") : "SuperAdmin"}',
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

            Text(context.tr('Platform Overview Metrics'), style: AppTypography.h2),
            AppSpacing.gapSm,

            metricsAsync.when(
              data: (metrics) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 800
                        ? 4
                        : (constraints.maxWidth > 600 ? 3 : 2);
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: crossAxisCount == 2 ? 1.4 : 1.5,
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
                  Center(child: Text(context.tr('Error loading metrics: {err}', {'err': '$err'}))),
            ),
            AppSpacing.gapLg,

            Text(context.tr('Management Modules'), style: AppTypography.h2),
            AppSpacing.gapSm,

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminUsers),
                  icon: const Icon(Icons.people_rounded),
                  label: Text(context.tr('Users Management')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminVerification),
                  icon: const Icon(Icons.verified_user_rounded),
                  label: Text(context.tr('Verification Queue')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminGroundVerificationPage()),
                    );
                  },
                  icon: const Icon(Icons.sports_soccer_rounded),
                  label: Text(context.tr('Ground Verification Requests')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
                  onPressed: () => _showAdminRegistrationsModal(context, ref),
                  icon: const Icon(Icons.app_registration_rounded),
                  label: Text(context.tr('Tournaments & Registrations')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminReports),
                  icon: const Icon(Icons.report_problem_rounded),
                  label: Text(context.tr('Report Center')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminMarketplace),
                  icon: const Icon(Icons.storefront_rounded),
                  label: Text(context.tr('Marketplace Admin')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminAuditLogs),
                  icon: const Icon(Icons.history_rounded),
                  label: Text(context.tr('Audit Logs')),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminAnalytics),
                  icon: const Icon(Icons.analytics_rounded),
                  label: Text(context.tr('Analytics')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  onPressed: () => context.push(AppRoutes.adminRefunds),
                  icon: const Icon(Icons.currency_rupee_rounded),
                  label: Text(context.tr('Refund & Claims Review')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                  onPressed: () => context.push(AppRoutes.policies),
                  icon: const Icon(Icons.policy_rounded),
                  label: Text(context.tr('Policy Governance')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white),
                  onPressed: () => _showAdminAddManagementModal(context, ref),
                  icon: const Icon(Icons.add_circle_rounded),
                  label: Text(context.tr('Add Manager (Sport, Ground, Academy, Coach, Product, Tournament)')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800, foregroundColor: Colors.white),
                  onPressed: () => _showAdminDeleteManagementModal(context, ref),
                  icon: const Icon(Icons.delete_forever_rounded),
                  label: Text(context.tr('Delete Manager (Player, Ground, Academy, Booking)')),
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
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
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
                Row(
                  children: [
                    Icon(Icons.app_registration_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      ctx.tr('All Tournament Registrations'),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ctx.tr('Inspect player rosters, captain contact details, and approve/reject registrations.'),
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
                        return Center(child: Text(context.tr('Error loading registrations: {error}', {'error': '${snapshot.error}'})));
                      }
                      final registrations = snapshot.data ?? [];
                      if (registrations.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox_rounded, size: 48, color: Colors.grey),
                              SizedBox(height: 12),
                              Text(context.tr('No tournament registrations found across the platform.')),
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
                            title: ctx.tr('Team Registration: {teamName}', {'teamName': '$teamName'}),
                            subtitle: ctx.tr('Event: {tournTitle} • Status: {status}', {'tournTitle': '$tournTitle', 'status': '$status'}),
                            category: 'Team Registration',
                            actionLabel: status == 'APPROVED' ? ctx.tr('Approved ✓') : ctx.tr('Approve Team'),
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
                                      SnackBar(content: Text(ctx.tr('Registration approved!')), backgroundColor: AppColors.primaryGreen),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(ctx.tr('Error: {e}', {'e': '$e'})), backgroundColor: Colors.red),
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
                                      SnackBar(content: Text(ctx.tr('Registration rejected!')), backgroundColor: Colors.red),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(ctx.tr('Error: {e}', {'e': '$e'})), backgroundColor: Colors.red),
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

  void _showAdminDeleteManagementModal(BuildContext context, WidgetRef ref) {
    int selectedTab = 0; // 0: Player, 1: Ground, 2: Academy, 3: Booking
    final idController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (stCtx, setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final categories = ['Player / User', 'Ground', 'Academy', 'Booking'];

          return Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    Row(
                      children: [
                        Icon(Icons.delete_forever_rounded, color: Colors.red.shade700, size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('Admin Deletion Center'),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('Permanently delete Players, Grounds, Academies, or Bookings connected to live backend.'),
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    
                    // Category Selector Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(categories.length, (idx) {
                          final isSel = selectedTab == idx;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(categories[idx], style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                              selected: isSel,
                              selectedColor: Colors.red.shade100,
                              labelStyle: TextStyle(color: isSel ? Colors.red.shade900 : Colors.black87),
                              onSelected: (selected) {
                                if (selected) {
                                  setModalState(() {
                                    selectedTab = idx;
                                    idController.clear();
                                  });
                                }
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      context.tr('Enter {selectedTab} ID or choose from list below:', {'selectedTab': '${categories[selectedTab]}'}),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: idController,
                      decoration: InputDecoration(
                        labelText: context.tr('{selectedTab} ID', {'selectedTab': '${categories[selectedTab]}'}),
                        hintText: 'e.g. ${selectedTab == 0 ? "usr_101" : selectedTab == 1 ? "grd_101" : selectedTab == 2 ? "acad_101" : "bk_101"}',
                        prefixIcon: const Icon(Icons.key_rounded, color: Colors.red),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: Text(context.tr('Delete {selectedTab}', {'selectedTab': '${categories[selectedTab]}'})),
                      onPressed: () async {
                        final targetId = idController.text.trim();
                        if (targetId.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('Please enter or select a valid {selectedTab} ID', {'selectedTab': '${categories[selectedTab]}'}))),
                          );
                          return;
                        }

                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (confirmCtx) => AlertDialog(
                            title: Text(context.tr('Delete {selectedTab} "{targetId}"?', {'selectedTab': '${categories[selectedTab]}', 'targetId': '$targetId'})),
                            content: Text(context.tr('Are you sure you want to permanently delete this {selectedTab} from the backend database? This action cannot be undone.', {'selectedTab': '${categories[selectedTab]}'})),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(confirmCtx, false), child: Text(context.tr('Cancel'))),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                onPressed: () => Navigator.pop(confirmCtx, true),
                                child: Text(context.tr('Confirm Permanent Delete'), style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          try {
                            if (selectedTab == 0) {
                              await ref.read(adminUsersNotifierProvider.notifier).deleteUser(targetId);
                            } else if (selectedTab == 1) {
                              await ref.read(groundRemoteDataSourceProvider).deleteGround(targetId);
                            } else if (selectedTab == 2) {
                              await ref.read(academyRemoteDataSourceProvider).deleteAcademy(targetId);
                            } else if (selectedTab == 3) {
                              await ref.read(groundRemoteDataSourceProvider).deleteBooking(targetId);
                            }

                            if (modalCtx.mounted) Navigator.pop(modalCtx);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.tr('🎉 {selectedTab} "{targetId}" deleted successfully!', {'selectedTab': '${categories[selectedTab]}', 'targetId': '$targetId'})),
                                  backgroundColor: Colors.red.shade800,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(context.tr('Failed to delete: {e}', {'e': '$e'}))),
                              );
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),

                    // Quick List Selector
                    if (selectedTab == 0) ...[
                      Text(context.tr('Recent Users / Players:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      FutureBuilder(
                        future: ref.read(userManagementRepositoryProvider).getUsers(),
                        builder: (context, AsyncSnapshot<List<AdminUser>> snapshot) {
                          final users = snapshot.data ?? [];
                          if (users.isEmpty) return Text(context.tr('No users found.'), style: TextStyle(fontSize: 11, color: Colors.grey));
                          return Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: users.map((u) {
                              return ActionChip(
                                avatar: const Icon(Icons.person, size: 14, color: Colors.red),
                                label: Text('${u.name} (${u.id})', style: const TextStyle(fontSize: 11)),
                                onPressed: () {
                                  setModalState(() {
                                    idController.text = u.id;
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ] else if (selectedTab == 1) ...[
                      Text(context.tr('Registered Sports Grounds:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      FutureBuilder(
                        future: ref.read(groundRemoteDataSourceProvider).getVenues(),
                        builder: (context, AsyncSnapshot<List<SportsVenue>> snapshot) {
                          final venues = snapshot.data ?? [];
                          if (venues.isEmpty) return Text(context.tr('No grounds found.'), style: TextStyle(fontSize: 11, color: Colors.grey));
                          return Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: venues.map((v) {
                              return ActionChip(
                                avatar: const Icon(Icons.stadium, size: 14, color: Colors.red),
                                label: Text('${v.name} (${v.id})', style: const TextStyle(fontSize: 11)),
                                onPressed: () {
                                  setModalState(() {
                                    idController.text = v.id;
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ] else if (selectedTab == 2) ...[
                      Text(context.tr('Registered Sports Academies:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      FutureBuilder(
                        future: ref.read(academyRemoteDataSourceProvider).getAllAcademies(),
                        builder: (context, AsyncSnapshot<List<AcademyModel>> snapshot) {
                          final academies = snapshot.data ?? [];
                          if (academies.isEmpty) return Text(context.tr('No academies found.'), style: TextStyle(fontSize: 11, color: Colors.grey));
                          return Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: academies.map((a) {
                              return ActionChip(
                                avatar: const Icon(Icons.school, size: 14, color: Colors.red),
                                label: Text('${a.name} (${a.id})', style: const TextStyle(fontSize: 11)),
                                onPressed: () {
                                  setModalState(() {
                                    idController.text = a.id;
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ] else if (selectedTab == 3) ...[
                      Text(context.tr('Hint for Booking Deletion:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('Enter any valid Ground Booking ID (e.g. bk_174000000) or navigate to Ground / Academy Bookings Inspector to delete.'),
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAdminAddManagementModal(BuildContext context, WidgetRef ref) {
    int selectedTab = 0; // 0: Sport, 1: Ground, 2: Academy, 3: Coach, 4: Product, 5: Tournament
    final field1Ctrl = TextEditingController(); // Name / Title / Specialization
    final field2Ctrl = TextEditingController(); // Description / Bio / City
    final field3Ctrl = TextEditingController(); // Icon / Address / State
    final field4Ctrl = TextEditingController(); // Price / Rate / Fee
    final field5Ctrl = TextEditingController(); // Coach Name / Extra

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (stCtx, setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final categories = ['Sport', 'Ground / Venue', 'Academy', 'Coach Profile', 'Product', 'Tournament'];

          return Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    Row(
                      children: [
                        Icon(Icons.add_circle_rounded, color: Color(0xFF10B981), size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('Admin Add & Creation Center'),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('Create and register new Sports, Grounds, Academies, Coaches, Products, or Tournaments directly in MySQL.'),
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    // Category Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(categories.length, (idx) {
                          final isSel = selectedTab == idx;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(categories[idx], style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                              selected: isSel,
                              selectedColor: const Color(0xFFD1FAE5),
                              labelStyle: TextStyle(color: isSel ? const Color(0xFF065F46) : Colors.black87),
                              onSelected: (selected) {
                                if (selected) {
                                  setModalState(() {
                                    selectedTab = idx;
                                    field1Ctrl.clear();
                                    field2Ctrl.clear();
                                    field3Ctrl.clear();
                                    field4Ctrl.clear();
                                  });
                                }
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Dynamic Form
                    if (selectedTab == 0) ...[
                      // Sport
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Sport Name'), hintText: context.tr('e.g. Swimming, Padel, Squash'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Description'), hintText: context.tr('Brief summary of the sport'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field3Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Icon / Emoji'), hintText: context.tr('e.g. 🏊 or swimming-pool'), border: OutlineInputBorder()),
                      ),
                    ] else if (selectedTab == 1) ...[
                      // Ground
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Ground / Turf Name'), hintText: context.tr('e.g. Royal Sports Arena'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('City'), hintText: context.tr('e.g. Bangalore'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field3Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Address'), hintText: context.tr('e.g. 100 Ft Road, Indiranagar'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field4Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: context.tr('Hourly Rate (₹)'), hintText: 'e.g. 1200', border: OutlineInputBorder()),
                      ),
                    ] else if (selectedTab == 2) ...[
                      // Academy
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Academy Name'), hintText: context.tr('e.g. Champions Badminton Academy'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('City'), hintText: context.tr('e.g. Mumbai'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field3Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Address'), hintText: context.tr('e.g. Sports Complex, Andheri West'), border: OutlineInputBorder()),
                      ),
                    ] else if (selectedTab == 3) ...[
                      // Coach Profile
                      TextField(
                        controller: field5Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Coach Full Name'), hintText: context.tr('e.g. Coach Rahul Sharma'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Specialization / Sport *'), hintText: context.tr('e.g. Cricket & Fitness'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Bio / Qualifications'), hintText: context.tr('e.g. NIS Certified, Ex-State Player'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field3Ctrl,
                        decoration: InputDecoration(labelText: context.tr('City & Location'), hintText: context.tr('e.g. Delhi NCR'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field4Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: context.tr('Hourly Rate (₹)'), hintText: 'e.g. 1000', border: OutlineInputBorder()),
                      ),
                    ] else if (selectedTab == 4) ...[
                      // Product
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Product Title'), hintText: context.tr('e.g. Yonex Pro Racket'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Category'), hintText: context.tr('e.g. Rackets, Apparel, Shoes'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field4Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: context.tr('Price (₹)'), hintText: 'e.g. 3499', border: OutlineInputBorder()),
                      ),
                    ] else if (selectedTab == 5) ...[
                      // Tournament
                      TextField(
                        controller: field1Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Tournament Title'), hintText: context.tr('e.g. All-India Cricket Cup 2026'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field2Ctrl,
                        decoration: InputDecoration(labelText: context.tr('Location / City'), hintText: context.tr('e.g. Pune'), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: field4Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: context.tr('Entry Fee (₹)'), hintText: 'e.g. 2500', border: OutlineInputBorder()),
                      ),
                    ],

                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      label: Text(context.tr('Create {selectedTab}', {'selectedTab': '${categories[selectedTab]}'}), style: const TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        final val1 = field1Ctrl.text.trim();
                        if (val1.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('Please enter valid name/title for {selectedTab}', {'selectedTab': '${categories[selectedTab]}'}))),
                          );
                          return;
                        }

                        try {
                          final apiClient = ref.read(apiClientProvider);

                          if (selectedTab == 0) {
                            // Sport
                            await apiClient.post('/sports', data: {
                              'name': val1,
                              'description': field2Ctrl.text.trim().isEmpty ? '$val1 sport' : field2Ctrl.text.trim(),
                              'icon': field3Ctrl.text.trim().isEmpty ? 'sports' : field3Ctrl.text.trim(),
                              'minPlayers': 1,
                              'maxPlayers': 22,
                            });
                            ref.invalidate(allSportsProvider);
                          } else if (selectedTab == 1) {
                            // Ground
                            await ref.read(groundRemoteDataSourceProvider).registerGround({
                              'name': val1,
                              'city': field2Ctrl.text.trim().isEmpty ? 'Bangalore' : field2Ctrl.text.trim(),
                              'state': 'Karnataka',
                              'address': field3Ctrl.text.trim().isEmpty ? 'Main Sports Complex' : field3Ctrl.text.trim(),
                              'hourlyRate': double.tryParse(field4Ctrl.text.trim()) ?? 1000.0,
                            });
                          } else if (selectedTab == 2) {
                            // Academy
                            await ref.read(academyRemoteDataSourceProvider).createAcademy({
                              'name': val1,
                              'city': field2Ctrl.text.trim().isEmpty ? 'Mumbai' : field2Ctrl.text.trim(),
                              'state': 'Maharashtra',
                              'address': field3Ctrl.text.trim().isEmpty ? 'Academy Arena' : field3Ctrl.text.trim(),
                              'description': 'Premier Sports Training Academy',
                            });
                          } else if (selectedTab == 3) {
                            // Coach Profile
                            await apiClient.post('/coaches', data: {
                              'name': field5Ctrl.text.trim().isEmpty ? '$val1 Coach' : field5Ctrl.text.trim(),
                              'specialization': val1,
                              'bio': field2Ctrl.text.trim().isEmpty ? 'Professional Coach' : field2Ctrl.text.trim(),
                              'qualification': field2Ctrl.text.trim(),
                              'city': field3Ctrl.text.trim().isEmpty ? 'Delhi' : field3Ctrl.text.trim(),
                              'state': 'Delhi',
                              'hourlyRate': double.tryParse(field4Ctrl.text.trim()) ?? 800.0,
                              'mode': 'BOTH',
                              'onlineEnabled': true,
                              'offlineEnabled': true,
                              'verificationStatus': 'VERIFIED',
                            });
                          } else if (selectedTab == 4) {
                            // Product
                            await apiClient.post('/admin/marketplace/products', data: {
                              'title': val1,
                              'category': field2Ctrl.text.trim().isEmpty ? 'Equipment' : field2Ctrl.text.trim(),
                              'price': double.tryParse(field4Ctrl.text.trim()) ?? 999.0,
                              'stock': 50,
                              'description': 'Official Sports Platform Gear',
                            });
                          } else if (selectedTab == 5) {
                            // Tournament
                            await apiClient.post('/tournaments', data: {
                              'title': val1,
                              'name': val1,
                              'location': field2Ctrl.text.trim().isEmpty ? 'Bangalore' : field2Ctrl.text.trim(),
                              'registrationFee': double.tryParse(field4Ctrl.text.trim()) ?? 1500.0,
                              'sportId': 'f348d568-6289-4a61-99cd-9a6c3296415f',
                              'maxTeams': 16,
                            });
                          }

                          ref.invalidate(adminDashboardProvider);

                          if (modalCtx.mounted) Navigator.pop(modalCtx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('🎉 {selectedTab} "{val1}" created successfully!', {'selectedTab': '${categories[selectedTab]}', 'val1': '$val1'})),
                                backgroundColor: const Color(0xFF10B981),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(context.tr('Failed to create {selectedTab}: {e}', {'selectedTab': '${categories[selectedTab]}', 'e': '$e'})), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
