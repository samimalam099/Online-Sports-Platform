import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../domain/entities/rbac_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_kpi_card.dart';
import '../widgets/admin_status_badge.dart';
import 'admin_ground_verification_page.dart';

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  int _activeSegmentIndex = 0; // 0: Overview, 1: Verifications, 2: Users, 3: Marketplace, 4: System
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentAdminAsync = ref.watch(currentAdminUserProvider);
    final metricsAsync = ref.watch(adminDashboardProvider);
    final authService = ref.watch(authorizationServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.tr('Sports Platform Admin'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh Dashboard'),
            onPressed: () {
              ref.invalidate(adminDashboardProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: context.tr('Log Out'),
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: const BoxDecoration(color: AppColors.primary),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.tr('PlayXera Enterprise'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr('System Administration Console'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.dashboard_rounded),
                    title: Text(context.tr('Dashboard Overview')),
                    selected: _activeSegmentIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _activeSegmentIndex = 0);
                    },
                  ),
                  currentAdminAsync.when(
                    data: (user) {
                      return Column(
                        children: [
                          if (authService.hasPermission(
                              user, Permission.usersRead))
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
                              leading:
                                  const Icon(Icons.report_problem_rounded),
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
                          if (authService.hasPermission(
                              user, Permission.auditRead))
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
            const Divider(height: 1),
            ListTile(
              leading:
                  const Icon(Icons.logout_rounded, color: AppColors.error),
              title: Text(
                context.tr('Log Out'),
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authNotifierProvider.notifier).signOut();
                if (mounted) context.go(AppRoutes.login);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Profile Welcome Banner
            currentAdminAsync.when(
              data: (user) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.admin_panel_settings_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${context.tr("Logged in as")} ${user?.name ?? "Administrator"}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Role: ${user != null && user.roles.isNotEmpty ? user.roles.first.name : "SuperAdmin"} • System Status: Operational',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),

            metricsAsync.when(
              data: (metrics) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Urgent Action Banner (Stripe / Vercel style)
                    if (metrics.pendingVerifications > 0 ||
                        metrics.openReports > 0)
                      _buildActionAlertBanner(
                        context,
                        metrics.pendingVerifications,
                        metrics.openReports,
                      ),

                    // Segmented Control Filter Tabs
                    _buildSegmentedTabBar(context, metrics),
                    const SizedBox(height: 14),

                    // Search Filter Bar
                    _buildSearchFilterBar(context),

                    // Active Segment View Content
                    _buildActiveSegmentContent(context, ref, metrics),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 40,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('Failed to load metrics: {err}', {'err': '$err'}),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => ref.invalidate(adminDashboardProvider),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(context.tr('Retry')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionAlertBanner(
    BuildContext context,
    int pendingVerifications,
    int openReports,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.amber.shade700.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.shade700.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.shade700.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.bolt_rounded, color: Colors.amber, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ACTION REQUIRED',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$pendingVerifications venue verifications & $openReports reports pending review',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _activeSegmentIndex = 1);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.black,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Review Queue →',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabBar(BuildContext context, dynamic metrics) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final segments = [
      {'key': 0, 'icon': Icons.dashboard_outlined, 'label': 'Overview'},
      {
        'key': 1,
        'icon': Icons.verified_user_outlined,
        'label': 'Verifications',
        'count': metrics?.pendingVerifications ?? 0,
      },
      {'key': 2, 'icon': Icons.people_outline_rounded, 'label': 'Users'},
      {'key': 3, 'icon': Icons.storefront_outlined, 'label': 'Marketplace'},
      {'key': 4, 'icon': Icons.admin_panel_settings_outlined, 'label': 'System'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: segments.map((seg) {
          final key = seg['key'] as int;
          final isSelected = _activeSegmentIndex == key;
          final count = seg['count'] as int?;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: InkWell(
              onTap: () => setState(() => _activeSegmentIndex = key),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.darkSurfaceVariant : Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder),
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      seg['icon'] as IconData,
                      size: 16,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      seg['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : Colors.black87),
                      ),
                    ),
                    if (count != null && count > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.amber.shade700
                              : AppColors.error,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveSegmentContent(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    switch (_activeSegmentIndex) {
      case 1:
        return _buildVerificationsSegment(context, ref, metrics);
      case 2:
        return _buildUsersSegment(context, ref, metrics);
      case 3:
        return _buildMarketplaceSegment(context, ref, metrics);
      case 4:
        return _buildSystemSegment(context, ref, metrics);
      case 0:
      default:
        return _buildOverviewSegment(context, ref, metrics);
    }
  }

  // 1. Overview Segment
  Widget _buildOverviewSegment(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Scorecards Grid
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.4,
          children: [
            AdminKpiCard(
              title: context.tr('Total Users'),
              value: '${metrics.totalUsers}',
              icon: Icons.people_rounded,
              color: AppColors.primary,
              trendText: '+12.4%',
              isPositiveTrend: true,
              onTap: () => setState(() => _activeSegmentIndex = 2),
            ),
            AdminKpiCard(
              title: context.tr('Total Revenue'),
              value: '₹${metrics.totalRevenueInRupees.toStringAsFixed(0)}',
              icon: Icons.payments_rounded,
              color: AppColors.primaryGreen,
              trendText: '+18.5%',
              isPositiveTrend: true,
              onTap: () => context.push(AppRoutes.adminAnalytics),
            ),
            AdminKpiCard(
              title: context.tr('Venues / Grounds'),
              value: '${metrics.totalVenues}',
              icon: Icons.sports_soccer_rounded,
              color: Colors.teal,
              trendText: '+8.0%',
              isPositiveTrend: true,
              onTap: () => setState(() => _activeSegmentIndex = 1),
            ),
            AdminKpiCard(
              title: context.tr('Academies'),
              value: '${metrics.totalAcademies}',
              icon: Icons.school_rounded,
              color: Colors.purple,
              trendText: '+5.2%',
              isPositiveTrend: true,
              onTap: () => setState(() => _activeSegmentIndex = 1),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Quick Module Shortcuts
        Text(context.tr('Primary Administrative Controls'),
            style: AppTypography.h3),
        const SizedBox(height: 10),

        _buildModuleCard(
          context,
          title: context.tr('Verification Center'),
          subtitle: context.tr('{count} pending venue & academy requests', {
            'count': '${metrics.pendingVerifications}',
          }),
          icon: Icons.verified_user_rounded,
          color: Colors.amber.shade800,
          badgeText: metrics.pendingVerifications > 0
              ? '${metrics.pendingVerifications} PENDING'
              : null,
          onTap: () => setState(() => _activeSegmentIndex = 1),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('User Directory & Moderation'),
          subtitle: context.tr('{count} total platform accounts', {
            'count': '${metrics.totalUsers}',
          }),
          icon: Icons.people_rounded,
          color: AppColors.primary,
          onTap: () => setState(() => _activeSegmentIndex = 2),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Marketplace Operations'),
          subtitle: context.tr('{count} catalog orders', {
            'count': '${metrics.totalOrders}',
          }),
          icon: Icons.storefront_rounded,
          color: AppColors.primaryGreen,
          onTap: () => setState(() => _activeSegmentIndex = 3),
        ),
      ],
    );
  }

  // 2. Verifications Segment
  Widget _buildVerificationsSegment(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    return Column(
      children: [
        _buildModuleCard(
          context,
          title: context.tr('Ground & Venue Inspections'),
          subtitle:
              context.tr('Inspect pitch photos, amenities & map locations'),
          icon: Icons.sports_soccer_rounded,
          color: AppColors.primary,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminGroundVerificationPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Verification Queue'),
          subtitle: context.tr('Academy & organizer approval requests'),
          icon: Icons.verified_user_rounded,
          color: Colors.amber.shade800,
          onTap: () => context.push(AppRoutes.adminVerification),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Report Center'),
          subtitle: context.tr('Resolve user flags & dispute reports'),
          icon: Icons.report_problem_outlined,
          color: AppColors.error,
          badgeText:
              metrics.openReports > 0 ? '${metrics.openReports} OPEN' : null,
          onTap: () => context.push(AppRoutes.adminReports),
        ),
      ],
    );
  }

  // 3. Users Segment
  Widget _buildUsersSegment(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    return Column(
      children: [
        _buildModuleCard(
          context,
          title: context.tr('Users Management Directory'),
          subtitle: context.tr('Inspect user profiles, suspend/activate'),
          icon: Icons.people_rounded,
          color: AppColors.primary,
          onTap: () => context.push(AppRoutes.adminUsers),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('RBAC Security & Roles'),
          subtitle: context.tr('Administrator access rights & permissions'),
          icon: Icons.admin_panel_settings_outlined,
          color: Colors.indigo,
          onTap: () => context.push(AppRoutes.adminUsers),
        ),
      ],
    );
  }

  // 4. Marketplace Segment
  Widget _buildMarketplaceSegment(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    return Column(
      children: [
        _buildModuleCard(
          context,
          title: context.tr('Marketplace Admin'),
          subtitle: context.tr('Products catalog, stock & delivery status'),
          icon: Icons.storefront_rounded,
          color: AppColors.primaryGreen,
          onTap: () => context.push(AppRoutes.adminMarketplace),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Tournaments & Registrations'),
          subtitle: context.tr('Inspect rosters & approve entries'),
          icon: Icons.emoji_events_outlined,
          color: Colors.purple,
          onTap: () => _showAdminRegistrationsModal(context, ref),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Refund & Claims Review'),
          subtitle: context.tr('Wallet refunds & claims audit'),
          icon: Icons.currency_rupee_rounded,
          color: Colors.teal,
          onTap: () => context.push(AppRoutes.adminRefunds),
        ),
      ],
    );
  }

  // 5. System Segment
  Widget _buildSystemSegment(
    BuildContext context,
    WidgetRef ref,
    dynamic metrics,
  ) {
    return Column(
      children: [
        _buildModuleCard(
          context,
          title: context.tr('Analytics Dashboard'),
          subtitle: context.tr('Traffic & revenue trends'),
          icon: Icons.analytics_rounded,
          color: Colors.deepOrange,
          onTap: () => context.push(AppRoutes.adminAnalytics),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Audit Logs'),
          subtitle: context.tr('Security history & IP logs'),
          icon: Icons.history_rounded,
          color: Colors.blueGrey,
          onTap: () => context.push(AppRoutes.adminAuditLogs),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Policy Governance'),
          subtitle: context.tr('Platform terms & privacy rules'),
          icon: Icons.policy_rounded,
          color: Colors.indigo,
          onTap: () => context.push(AppRoutes.policies),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Add Management Override'),
          subtitle: context.tr('Create sports, venues & coaches'),
          icon: Icons.add_circle_outline_rounded,
          color: AppColors.primaryGreen,
          onTap: () => _showAdminAddManagementModal(context, ref),
        ),
        const SizedBox(height: 10),
        _buildModuleCard(
          context,
          title: context.tr('Delete Data Center'),
          subtitle: context.tr('Safely purge records'),
          icon: Icons.delete_forever_rounded,
          color: AppColors.error,
          onTap: () => _showAdminDeleteManagementModal(context, ref),
        ),
      ],
    );
  }

  Widget _buildSearchFilterBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: context.tr('Search admin modules, controls & tools...'),
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _searchController.text.trim().toLowerCase();

    if (query.isNotEmpty) {
      final matchesTitle = title.toLowerCase().contains(query);
      final matchesSubtitle = subtitle.toLowerCase().contains(query);
      final matchesBadge = badgeText?.toLowerCase().contains(query) ?? false;
      if (!matchesTitle && !matchesSubtitle && !matchesBadge) {
        return const SizedBox.shrink();
      }
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Colors.grey,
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkSurface
                : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.82,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      ctx.tr('Tournament Registrations'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ctx.tr('Inspect rosters & approve entries.'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Divider(height: 24),
                Expanded(
                  child: Center(
                    child: Text(
                      ctx.tr('No pending tournament entries.'),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAdminAddManagementModal(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final field1Ctrl = TextEditingController();
    final field2Ctrl = TextEditingController();
    final field3Ctrl = TextEditingController();
    final field4Ctrl = TextEditingController();
    final field5Ctrl = TextEditingController();
    int selectedTab = 0;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ctx.tr('Quick Add Override'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: field1Ctrl,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Title / Name'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(ctx.tr('Done')),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAdminDeleteManagementModal(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Data Delete Center')),
        content: Text(
          ctx.tr('Select data records to safely purge from platform storage.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('Close')),
          ),
        ],
      ),
    );
  }
}
