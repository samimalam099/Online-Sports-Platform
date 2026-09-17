import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/organizer_auth_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../widgets/activity_list.dart';
import '../widgets/dashboard_skeleton_loader.dart';
import '../widgets/event_card.dart';
import '../widgets/event_details_modal.dart';
import '../widgets/match_card.dart';
import '../widgets/organizer_header.dart';
import '../widgets/organizer_sidebar.dart';
import '../widgets/pending_action_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/stat_detail_modal.dart';

class OrganizerDashboardPage extends ConsumerStatefulWidget {
  final String activeTab;

  const OrganizerDashboardPage({
    super.key,
    this.activeTab = 'dashboard',
  });

  @override
  ConsumerState<OrganizerDashboardPage> createState() =>
      _OrganizerDashboardPageState();
}

class _OrganizerDashboardPageState
    extends ConsumerState<OrganizerDashboardPage> {
  late String _currentTab;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _currentTab = widget.activeTab;
  }

  @override
  void didUpdateWidget(covariant OrganizerDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeTab != widget.activeTab) {
      setState(() {
        _currentTab = widget.activeTab;
      });
    }
  }

  void _onSelectTab(String tabKey) {
    if (tabKey == 'create_event') {
      context.push(AppRoutes.organizerEventsCreate);
      return;
    }
    if (tabKey == 'logout') {
      _handleLogout();
      return;
    }

    setState(() {
      _currentTab = tabKey;
    });

    switch (tabKey) {
      case 'dashboard':
        context.go(AppRoutes.organizerDashboard);
        break;
      case 'events':
        context.go(AppRoutes.organizerEvents);
        break;
      case 'teams':
        context.go(AppRoutes.organizerTeams);
        break;
      case 'players':
        context.go(AppRoutes.organizerPlayers);
        break;
      case 'matches':
      case 'fixtures':
      case 'results':
        context.go(AppRoutes.organizerMatches);
        break;
      case 'rules':
        context.go(AppRoutes.organizerRules);
        break;
      case 'settings':
      case 'profile':
        context.go(AppRoutes.organizerSettings);
        break;
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text(
            'Are you sure you want to log out of PlayXera Organizer Hub?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(organizerAuthStateProvider.notifier).logout();
      if (mounted) {
        context.go(AppRoutes.organizerLogin);
      }
    }
  }

  String _getPageTitle() {
    switch (_currentTab) {
      case 'events':
        return 'My Events & Tournaments';
      case 'teams':
        return 'Registered Teams Roster';
      case 'players':
        return 'Registered Players Directory';
      case 'matches':
      case 'fixtures':
      case 'results':
        return 'Matches, Fixtures & Results';
      case 'rules':
        return 'Rules & Regulations';
      case 'settings':
      case 'profile':
        return 'Organization Settings';
      case 'dashboard':
      default:
        return 'Organizer Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(organizerAuthStateProvider);
    final organizer = authState.organizer;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = MediaQuery.of(context).size.width >= 960;
    final dashboardAsync = ref.watch(organizerDashboardDataProvider);

    return Scaffold(
      drawer: isDesktop
          ? null
          : Drawer(
              child: OrganizerSidebar(
                activeTab: _currentTab,
                onSelectTab: (key) {
                  Navigator.pop(context);
                  _onSelectTab(key);
                },
                onLogout: () {
                  Navigator.pop(context);
                  _handleLogout();
                },
              ),
            ),
      body: Row(
        children: [
          // Desktop Left Sidebar
          if (isDesktop)
            OrganizerSidebar(
              activeTab: _currentTab,
              onSelectTab: _onSelectTab,
              onLogout: _handleLogout,
            ),

          // Main View Layout
          Expanded(
            child: Column(
              children: [
                // Top Header Bar
                OrganizerHeader(
                  title: _getPageTitle(),
                  organizer: organizer,
                  notifications: dashboardAsync.asData?.value.notifications ?? [],
                  onSearchChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  onSelectMenuOption: (opt) {
                    if (opt == 'logout') {
                      _handleLogout();
                    } else if (opt == 'profile' || opt == 'settings') {
                      _onSelectTab('settings');
                    }
                  },
                  onClearNotifications: () {},
                ),
                const Divider(height: 1),

                // Main Content View Body
                Expanded(
                  child: dashboardAsync.when(
                    loading: () => const DashboardSkeletonLoader(),
                    error: (err, stack) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded,
                                size: 48, color: Colors.red),
                            const SizedBox(height: 12),
                            Text('Failed to load dashboard data: $err'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => ref.refresh(
                                  organizerDashboardDataProvider),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (data) => _buildTabContent(context, data, isDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    BuildContext context,
    dynamic data,
    bool isDark,
  ) {
    switch (_currentTab) {
      case 'events':
        return _buildEventsView(context, data, isDark);
      case 'teams':
        return _buildTeamsView(context, data, isDark);
      case 'players':
        return _buildPlayersView(context, data, isDark);
      case 'matches':
      case 'fixtures':
      case 'results':
        return _buildMatchesView(context, data, isDark);
      case 'rules':
        return _buildRulesView(context, isDark);
      case 'settings':
      case 'profile':
        return _buildSettingsView(context, isDark);
      case 'dashboard':
      default:
        return _buildOverviewDashboard(context, data, isDark);
    }
  }

  Widget _buildOverviewDashboard(
    BuildContext context,
    dynamic data,
    bool isDark,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final statCrossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 768
            ? 3
            : 2;

    return RefreshIndicator(
      onRefresh: () async {
        ref.refresh(organizerDashboardDataProvider);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E395B), Color(0xFF1A5F7A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(40),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome Back, Organizer! 🏆',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Manage your tournaments, approve teams, schedule fixtures, and publish live results.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 12),
                          ),
                          onPressed: () =>
                              context.push(AppRoutes.organizerEventsCreate),
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 18),
                          label: const Text(
                            'Create New Event',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 1. Statistics Cards (7 KPI Cards)
            Text('Tournament Statistics', style: AppTypography.h3),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: statCrossAxisCount,
              childAspectRatio: 1.35,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                StatCard(
                  title: 'Total Events',
                  value: '${data.totalEvents}',
                  description: 'Hosted Season 2026',
                  icon: Icons.emoji_events_rounded,
                  color: const Color(0xFF0E395B),
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.totalEvents, data: data),
                ),
                StatCard(
                  title: 'Active Events',
                  value: '${data.activeEvents}',
                  description: 'Currently Running',
                  icon: Icons.bolt_rounded,
                  color: AppColors.primaryGreen,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.activeEvents, data: data),
                ),
                StatCard(
                  title: 'Upcoming Matches',
                  value: '${data.upcomingMatchesCount}',
                  description: 'Scheduled Fixtures',
                  icon: Icons.calendar_month_rounded,
                  color: Colors.orange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.upcomingMatches, data: data),
                ),
                StatCard(
                  title: 'Registered Teams',
                  value: '${data.registeredTeamsCount}',
                  description: 'Verified Squads',
                  icon: Icons.groups_rounded,
                  color: Colors.purple,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredTeams, data: data),
                ),
                StatCard(
                  title: 'Registered Players',
                  value: '${data.registeredPlayersCount}',
                  description: 'Active Rosters',
                  icon: Icons.person_rounded,
                  color: Colors.teal,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredPlayers, data: data),
                ),
                StatCard(
                  title: 'Completed Matches',
                  value: '${data.completedMatchesCount}',
                  description: 'Results Validated',
                  icon: Icons.check_circle_rounded,
                  color: Colors.blue,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.completedMatches, data: data),
                ),
                StatCard(
                  title: 'Pending Approvals',
                  value: '${data.pendingApprovalsCount}',
                  description: 'Awaiting Verification',
                  icon: Icons.pending_actions_rounded,
                  color: Colors.deepOrange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.pendingApprovals, data: data),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // 2. Quick Actions Section
            Text('Quick Actions', style: AppTypography.h3),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: screenWidth > 900 ? 3 : 2,
              childAspectRatio: 2.8,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                QuickActionCard(
                  title: 'Create New Event',
                  subtitle: 'Set format, prizes & rules',
                  icon: Icons.add_circle_outline_rounded,
                  color: AppColors.primary,
                  onTap: () => context.push(AppRoutes.organizerEventsCreate),
                ),
                QuickActionCard(
                  title: 'Add Team',
                  subtitle: 'Register new squad',
                  icon: Icons.group_add_outlined,
                  color: Colors.purple,
                  onTap: () => _onSelectTab('teams'),
                ),
                QuickActionCard(
                  title: 'View Players',
                  subtitle: 'Rosters & IDs',
                  icon: Icons.person_search_outlined,
                  color: Colors.teal,
                  onTap: () => _onSelectTab('players'),
                ),
                QuickActionCard(
                  title: 'Create Match',
                  subtitle: 'Add fixture entry',
                  icon: Icons.sports_soccer_outlined,
                  color: Colors.blue,
                  onTap: () => _onSelectTab('matches'),
                ),
                QuickActionCard(
                  title: 'Manage Fixtures',
                  subtitle: 'Draws & schedules',
                  icon: Icons.calendar_month_outlined,
                  color: Colors.orange,
                  onTap: () => _onSelectTab('matches'),
                ),
                QuickActionCard(
                  title: 'Update Results',
                  subtitle: 'Enter final scores',
                  icon: Icons.scoreboard_outlined,
                  color: AppColors.primaryGreen,
                  onTap: () => _onSelectTab('matches'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // 3. Main Split View: Upcoming Events & Pending Actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Upcoming Events Column
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upcoming Events', style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('events'),
                            child: const Text('View All Events'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...data.upcomingEvents.map((evt) {
                        return EventCard(
                          event: evt,
                          onView: () => EventDetailsModal.show(context, evt),
                          onManage: () => EventDetailsModal.show(context, evt),
                        );
                      }).toList(),

                      const SizedBox(height: 20),
                      // Upcoming Matches Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upcoming Matches', style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('matches'),
                            child: const Text('View All Matches'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...data.upcomingMatches.map((m) {
                        return MatchCard(
                          match: m,
                          onViewMatch: () => context.push(AppRoutes.liveScoring),
                        );
                      }).toList(),
                    ],
                  ),
                ),

                if (screenWidth > 900) ...[
                  const SizedBox(width: 20),
                  // Sidebar Column: Pending Actions & Activity Stream
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending Actions', style: AppTypography.h3),
                        const SizedBox(height: 12),
                        ...data.pendingActions.map((pa) {
                          return PendingActionCard(
                            title: pa.title,
                            subtitle: pa.subtitle,
                            category: pa.category,
                            actionLabel: pa.actionLabel,
                            onAction: () => _onSelectTab('teams'),
                          );
                        }).toList(),

                        const SizedBox(height: 20),
                        ActivityList(activities: data.recentActivities),
                      ],
                    ),
                  ),
                ],
              ],
            ),

            // Mobile/Tablet Layout for Pending Actions & Activities
            if (screenWidth <= 900) ...[
              const SizedBox(height: 24),
              Text('Pending Actions', style: AppTypography.h3),
              const SizedBox(height: 12),
              ...data.pendingActions.map((pa) {
                return PendingActionCard(
                  title: pa.title,
                  subtitle: pa.subtitle,
                  category: pa.category,
                  actionLabel: pa.actionLabel,
                  onAction: () => _onSelectTab('teams'),
                );
              }).toList(),
              const SizedBox(height: 24),
              ActivityList(activities: data.recentActivities),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventsView(BuildContext context, dynamic data, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('My Events & Tournaments', style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => context.push(AppRoutes.organizerEventsCreate),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text('Create Event', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: data.upcomingEvents.length,
              itemBuilder: (ctx, index) {
                final evt = data.upcomingEvents[index];
                return EventCard(
                  event: evt,
                  onView: () => EventDetailsModal.show(context, evt),
                  onManage: () => EventDetailsModal.show(context, evt),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamsView(BuildContext context, dynamic data, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registered Teams & Approvals', style: AppTypography.h2),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildTeamTile('Jaipur Strikers XI', 'Cricket • Captain: Suresh Kumar', true),
                _buildTeamTile('Pink City Warriors', 'Football • Captain: Amit Verma', false),
                _buildTeamTile('Royal Royals Club', 'Cricket • Captain: Vikram Singh', true),
                _buildTeamTile('Desert Panthers FC', 'Football • Captain: Rahul Sharma', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamTile(String name, String details, bool isApproved) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.groups_rounded, color: Colors.purple),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(details),
        trailing: isApproved
            ? const Chip(
                label: Text('Approved', style: TextStyle(color: Colors.white, fontSize: 11)),
                backgroundColor: AppColors.primaryGreen,
              )
            : ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                onPressed: () {},
                child: const Text('Approve Team', style: TextStyle(color: Colors.white)),
              ),
      ),
    );
  }

  Widget _buildPlayersView(BuildContext context, dynamic data, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registered Players Roster', style: AppTypography.h2),
          const SizedBox(height: 12),
          Text('${data.registeredPlayersCount} total verified players across all divisions.'),
        ],
      ),
    );
  }

  Widget _buildMatchesView(BuildContext context, dynamic data, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Matches & Fixtures', style: AppTypography.h2),
              ElevatedButton.icon(
                onPressed: () => context.push(AppRoutes.liveScoring),
                icon: const Icon(Icons.score_rounded),
                label: const Text('Live Scorekeeper'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: data.upcomingMatches.length,
              itemBuilder: (ctx, index) {
                final m = data.upcomingMatches[index];
                return MatchCard(
                  match: m,
                  onViewMatch: () => context.push(AppRoutes.liveScoring),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesView(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tournament Rules & Regulations', style: AppTypography.h2),
          const SizedBox(height: 16),
          const Text(
              'Configure official playing conditions, code of conduct, tie-breaker rules, and equipment specs for all events.'),
        ],
      ),
    );
  }

  Widget _buildSettingsView(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Organization Settings', style: AppTypography.h2),
          const SizedBox(height: 16),
          const Text(
              'Update organization details, banking payout accounts, and admin staff permissions.'),
        ],
      ),
    );
  }
}
