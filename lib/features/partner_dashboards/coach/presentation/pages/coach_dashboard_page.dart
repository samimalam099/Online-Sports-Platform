import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../auth/presentation/providers/auth_notifier.dart';
import '../../../../coaches/domain/entities/coach_dashboard_models.dart';
import '../../../../coaches/presentation/providers/coach_dashboard_providers.dart';
import '../../../../coaches/presentation/providers/coach_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class CoachDashboardPage extends ConsumerStatefulWidget {
  const CoachDashboardPage({super.key});

  @override
  ConsumerState<CoachDashboardPage> createState() => _CoachDashboardPageState();
}

class _CoachDashboardPageState extends ConsumerState<CoachDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refreshAll() {
    ref.invalidate(coachDashboardStatsProvider);
    ref.invalidate(coachRequestsProvider);
    ref.invalidate(coachPlayersProvider);
    ref.invalidate(coachSessionsProvider);
    ref.invalidate(coachPlansProvider);
  }

  Future<void> _confirmAndLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Logout')),
        content: Text(ctx.tr('Are you sure you want to sign out of your coach account?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(ctx.tr('Logout')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (context.mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(coachDashboardStatsProvider);

    final hasMultipleWorkspaces = (currentUser?.roles.length ?? 0) > 1;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr('Coach Dashboard')),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: context.tr('Wallet & Earnings'),
            onPressed: () => context.push(AppRoutes.coachEarnings),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh Data'),
            onPressed: _refreshAll,
          ),
          if (hasMultipleWorkspaces)
            IconButton(
              icon: const Icon(Icons.swap_horiz_rounded),
              tooltip: context.tr('Switch Workspace'),
              onPressed: () => context.push(AppRoutes.workspaceSelection),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.tr('Settings'),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: context.tr('Logout'),
            onPressed: () => _confirmAndLogout(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.all(3),
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(50),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark ? Colors.white70 : const Color(0xFF64748B),
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  Tab(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.dashboard_outlined, size: 15),
                          const SizedBox(width: 6),
                          Text(context.tr('Overview')),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.groups_outlined, size: 15),
                          const SizedBox(width: 6),
                          Text(context.tr('Players')),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.event_note_outlined, size: 15),
                          const SizedBox(width: 6),
                          Text(context.tr('Sessions')),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.inbox_outlined, size: 15),
                          const SizedBox(width: 6),
                          Text(context.tr('Requests & Plans')),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(context, currentUser, statsAsync),
          _buildPlayersTab(context),
          _buildSessionsTab(context),
          _buildPlansAndRequestsTab(context),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSessionModal(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('New Session')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OVERVIEW TAB
  // ---------------------------------------------------------------------------
  Widget _buildOverviewTab(
      BuildContext context, dynamic currentUser, AsyncValue<CoachDashboardStats> statsAsync) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: AppSpacing.insetAllLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Clean Coach Profile Header
          Container(
            width: double.infinity,
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primary.withAlpha(25),
                  backgroundImage: currentUser?.profileImageUrl != null &&
                          currentUser!.profileImageUrl!.isNotEmpty &&
                          (currentUser.profileImageUrl!.startsWith('http://') ||
                              currentUser.profileImageUrl!.startsWith('https://'))
                      ? NetworkImage(currentUser.profileImageUrl!)
                      : null,
                  child: currentUser?.profileImageUrl == null ||
                          currentUser!.profileImageUrl!.isEmpty ||
                          (!currentUser.profileImageUrl!.startsWith('http://') &&
                              !currentUser.profileImageUrl!.startsWith('https://'))
                      ? const Icon(Icons.sports_rounded, color: AppColors.primary, size: 26)
                      : null,
                ),
                AppSpacing.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser?.name ?? context.tr('Head Coach'),
                        style: AppTypography.h2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currentUser?.email ?? context.tr('Coach Workspace'),
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => context.push(AppRoutes.coachAvailability),
                  icon: const Icon(Icons.schedule_rounded, size: 15),
                  label: Text(context.tr('Availability'), style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          AppSpacing.gapLg,

          // Stats Grid (Unified 2x2 clean cards)
          Text(context.tr('Overview'), style: AppTypography.h3),
          AppSpacing.gapSm,

          statsAsync.when(
            data: (stats) => GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                _buildStatCard('Active Trainees', '${stats.totalPlayers}',
                    Icons.groups_outlined, AppColors.primary),
                _buildStatCard("Today's Sessions", '${stats.todaysSessions}',
                    Icons.event_available_outlined, AppColors.primary),
                _buildStatCard('Pending Requests', '${stats.pendingRequests}',
                    Icons.person_add_outlined, Colors.amber.shade700),
                _buildStatCard(
                    'Monthly Earnings',
                    '₹${(stats.monthlyEarningsInPaise / 100).toStringAsFixed(0)}',
                    Icons.payments_outlined,
                    AppColors.primaryGreen),
              ],
            ),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, __) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(child: Text(context.tr('Unable to load coach metrics.'))),
                    TextButton(
                      onPressed: _refreshAll,
                      child: Text(context.tr('Retry')),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppSpacing.gapLg,

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showCreatePlanModal(context),
                  icon: const Icon(Icons.note_add_outlined, size: 17),
                  label: Text(
                    context.tr('Add Plan'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _tabController.animateTo(3),
                  icon: const Icon(Icons.inbox_outlined, size: 17),
                  label: Text(
                    context.tr('Requests'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapLg,

          // Recent Activity Preview
          Text(context.tr('Upcoming Today'), style: AppTypography.h2),
          AppSpacing.gapSm,
          ref.watch(coachSessionsProvider).when(
                data: (sessions) {
                  final today = sessions.take(3).toList();
                  if (today.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            context.tr('No sessions scheduled for today.'),
                            style: AppTypography.caption,
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: today.map((s) => _buildSessionCard(context, s)).toList(),
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const SizedBox(),
              ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PLAYERS TAB
  // ---------------------------------------------------------------------------
  Widget _buildPlayersTab(BuildContext context) {
    final playersAsync = ref.watch(coachPlayersProvider);

    return playersAsync.when(
      data: (players) {
        if (players.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.groups_outlined, size: 64, color: Colors.grey),
                AppSpacing.gapMd,
                Text(context.tr('No Connected Players Yet'), style: AppTypography.h2),
                const SizedBox(height: 8),
                Text(
                  context.tr('Accept player requests or share your coach profile to connect players.'),
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: AppSpacing.insetAllLg,
          itemCount: players.length,
          separatorBuilder: (_, __) => AppSpacing.gapSm,
          itemBuilder: (context, index) {
            final player = players[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  backgroundImage: player.profileImage.isNotEmpty &&
                          (player.profileImage.startsWith('http://') ||
                              player.profileImage.startsWith('https://'))
                      ? NetworkImage(player.profileImage)
                      : null,
                  child: player.profileImage.isEmpty ||
                          (!player.profileImage.startsWith('http://') &&
                              !player.profileImage.startsWith('https://'))
                      ? Text(player.name.isNotEmpty ? player.name[0].toUpperCase() : 'P')
                      : null,
                ),
                title: Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(context.tr('{sport} • {sessionCount} Sessions Completed', {'sport': '${player.sport}', 'sessionCount': '${player.sessionCount}'})),
                trailing: PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'notes') _showUpdateNotesDialog(context, player);
                    if (val == 'performance') _showAddPerformanceDialog(context, player);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'notes', child: Text(context.tr('Edit Coach Notes'))),
                    PopupMenuItem(value: 'performance', child: Text(context.tr('Add Performance Score'))),
                  ],
                ),
                onTap: () => _showPlayerDetailsSheet(context, player),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _buildErrorState(
        context,
        context.tr('Unable to load connected players.'),
        () => ref.invalidate(coachPlayersProvider),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SESSIONS TAB
  // ---------------------------------------------------------------------------
  Widget _buildSessionsTab(BuildContext context) {
    final sessionsAsync = ref.watch(coachSessionsProvider);

    return sessionsAsync.when(
      data: (sessions) {
        if (sessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.event_busy_rounded, size: 64, color: Colors.grey),
                AppSpacing.gapMd,
                Text(context.tr('No Training Sessions Found'), style: AppTypography.h2),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _showCreateSessionModal(context),
                  icon: const Icon(Icons.add),
                  label: Text(context.tr('Create First Session')),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: AppSpacing.insetAllLg,
          itemCount: sessions.length,
          separatorBuilder: (_, __) => AppSpacing.gapSm,
          itemBuilder: (context, index) => _buildSessionCard(context, sessions[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _buildErrorState(
        context,
        context.tr('Unable to load training sessions.'),
        () => ref.invalidate(coachSessionsProvider),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PLANS AND REQUESTS TAB
  // ---------------------------------------------------------------------------
  Widget _buildPlansAndRequestsTab(BuildContext context) {
    final requestsAsync = ref.watch(coachRequestsProvider);
    final plansAsync = ref.watch(coachPlansProvider);

    return SingleChildScrollView(
      padding: AppSpacing.insetAllLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Requests Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Pending Player Requests'), style: AppTypography.h2),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(coachRequestsProvider),
              ),
            ],
          ),
          AppSpacing.gapSm,
          requestsAsync.when(
            data: (reqs) {
              if (reqs.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(context.tr('No pending requests from players.'),
                        style: AppTypography.caption),
                  ),
                );
              }
              return Column(
                children: reqs.map((r) => _buildRequestCard(context, r)).toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => _buildErrorState(
              context,
              context.tr('Unable to load player requests.'),
              () => ref.invalidate(coachRequestsProvider),
            ),
          ),

          AppSpacing.gapLg,

          // Plans Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Training Plans'), style: AppTypography.h2),
              ElevatedButton.icon(
                onPressed: () => _showCreatePlanModal(context),
                icon: const Icon(Icons.add, size: 16),
                label: Text(context.tr('Add Plan')),
              ),
            ],
          ),
          AppSpacing.gapSm,
          plansAsync.when(
            data: (plans) {
              if (plans.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(context.tr('No custom training plans created yet.'),
                        style: AppTypography.caption),
                  ),
                );
              }
              return Column(
                children: plans.map((p) => _buildPlanCard(context, p)).toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => _buildErrorState(
              context,
              context.tr('Unable to load training plans.'),
              () => ref.invalidate(coachPlansProvider),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------
  Widget _buildErrorState(BuildContext context, String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 42, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, style: AppTypography.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr('Retry')),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: AppSpacing.insetAllSm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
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

  Widget _buildSessionCard(BuildContext context, CoachSessionItem session) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(session.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${session.sportName} • ${session.date} (${session.startTime} - ${session.endTime})\n${context.tr('{mode} • {length}/{maxParticipants} Registered', {'mode': '${session.mode}', 'length': '${session.participants.length}', 'maxParticipants': '${session.maxParticipants}'})}',
        ),
        isThreeLine: true,
        trailing: session.participants.isNotEmpty
            ? OutlinedButton(
                onPressed: () => _showMarkAttendanceDialog(context, session),
                child: Text(context.tr('Attendance')),
              )
            : Chip(
                label: Text(session.status),
                backgroundColor: session.status == 'COMPLETED'
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
              ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, CoachRequestItem r) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(r.playerName.isNotEmpty ? r.playerName[0].toUpperCase() : 'P'),
        ),
        title: Text(r.playerName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${r.sport} • ${r.note.isNotEmpty ? r.note : 'Wants to join training'}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              tooltip: context.tr('Accept'),
              onPressed: () async {
                final ds = ref.read(coachRemoteDataSourceProvider);
                await ds.acceptCoachRequest(r.id);
                _refreshAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('Player request accepted!'))),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.cancel, color: Colors.red),
              tooltip: context.tr('Reject'),
              onPressed: () async {
                final ds = ref.read(coachRemoteDataSourceProvider);
                await ds.rejectCoachRequest(r.id);
                _refreshAll();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, CoachPlanItem plan) {
    return Card(
      child: ListTile(
        title: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${plan.type} • ${plan.sportName} (${plan.targetLevel})\n${plan.description}'),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final ds = ref.read(coachRemoteDataSourceProvider);
            await ds.deleteCoachPlan(plan.id);
            _refreshAll();
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DIALOGS & MODALS
  // ---------------------------------------------------------------------------
  void _showCreateSessionModal(BuildContext context) {
    final titleCtrl = TextEditingController();
    final sportCtrl = TextEditingController(text: 'Badminton');
    final dateCtrl = TextEditingController(
        text: DateTime.now().toString().split(' ')[0]);
    final startCtrl = TextEditingController(text: '08:00 AM');
    final endCtrl = TextEditingController(text: '09:30 AM');
    final locCtrl = TextEditingController(text: 'Academy Court 1');
    final maxCtrl = TextEditingController(text: '10');
    final feeCtrl = TextEditingController(text: '500');
    String mode = 'OFFLINE';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ctx.tr('Create Training Session'), style: AppTypography.h2),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: ctx.tr('Session Title'),
                    hintText: ctx.tr('e.g. Morning Drill'),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sportCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('Sport')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: mode,
                        items: [
                          DropdownMenuItem(
                            value: 'OFFLINE',
                            child: Text(ctx.tr('Offline'), overflow: TextOverflow.ellipsis),
                          ),
                          DropdownMenuItem(
                            value: 'ONLINE',
                            child: Text(ctx.tr('Online'), overflow: TextOverflow.ellipsis),
                          ),
                        ],
                        onChanged: (val) => setModalState(() => mode = val!),
                        decoration: InputDecoration(labelText: ctx.tr('Mode')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dateCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Date (YYYY-MM-DD)')),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('Start Time')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: endCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('End Time')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locCtrl,
                  decoration: InputDecoration(
                      labelText: mode == 'ONLINE' ? ctx.tr('Meeting Link (Zoom/Google Meet)') : ctx.tr('Venue / Location')),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: ctx.tr('Max Players')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: feeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: ctx.tr('Fee (₹)')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleCtrl.text.isEmpty) return;
                      final ds = ref.read(coachRemoteDataSourceProvider);
                      await ds.createCoachSession({
                        'title': titleCtrl.text,
                        'sportName': sportCtrl.text,
                        'date': dateCtrl.text,
                        'startTime': startCtrl.text,
                        'endTime': endCtrl.text,
                        'mode': mode,
                        'location': locCtrl.text,
                        'maxParticipants': int.tryParse(maxCtrl.text) ?? 10,
                        'fee': double.tryParse(feeCtrl.text) ?? 0.0,
                      });
                      if (ctx.mounted) Navigator.pop(ctx);
                      _refreshAll();
                    },
                    child: Text(ctx.tr('Create Session')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreatePlanModal(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final sportCtrl = TextEditingController(text: 'General');
    String type = 'WEEKLY';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(ctx.tr('Create Training Plan')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Plan Title')),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: type,
                  items: [
                    DropdownMenuItem(value: 'DAILY', child: Text(ctx.tr('Daily Routine'))),
                    DropdownMenuItem(value: 'WEEKLY', child: Text(ctx.tr('Weekly Microcycle'))),
                    DropdownMenuItem(value: 'MONTHLY', child: Text(ctx.tr('Monthly Plan'))),
                  ],
                  onChanged: (val) => setDialogState(() => type = val!),
                  decoration: InputDecoration(labelText: ctx.tr('Plan Type')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sportCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Sport')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: ctx.tr('Drills & Description')),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.isEmpty) return;
                final ds = ref.read(coachRemoteDataSourceProvider);
                await ds.createCoachPlan({
                  'title': titleCtrl.text,
                  'type': type,
                  'sportName': sportCtrl.text,
                  'description': descCtrl.text,
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _refreshAll();
              },
              child: Text(ctx.tr('Save Plan')),
            ),
          ],
        ),
      ),
    );
  }

  void _showMarkAttendanceDialog(BuildContext context, CoachSessionItem session) {
    final Map<String, String> statusMap = {};
    for (final p in session.participants) {
      statusMap[p.playerId] = 'PRESENT';
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(ctx.tr('Mark Attendance ({title})', {'title': '${session.title}'})),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: session.participants.length,
              itemBuilder: (ctx, i) {
                final p = session.participants[i];
                final currentStatus = statusMap[p.playerId] ?? 'PRESENT';
                return ListTile(
                  title: Text(p.name),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'PRESENT', label: Text('P')),
                      ButtonSegment(value: 'LATE', label: Text('L')),
                      ButtonSegment(value: 'ABSENT', label: Text('A')),
                    ],
                    selected: {currentStatus},
                    onSelectionChanged: (val) {
                      setDialogState(() {
                        statusMap[p.playerId] = val.first;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
            ElevatedButton(
              onPressed: () async {
                final ds = ref.read(coachRemoteDataSourceProvider);
                final records = statusMap.entries
                    .map((e) => {'playerId': e.key, 'status': e.value})
                    .toList();
                await ds.markSessionAttendance(session.id, records);
                if (ctx.mounted) Navigator.pop(ctx);
                _refreshAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(ctx.tr('Attendance updated successfully!'))),
                  );
                }
              },
              child: Text(ctx.tr('Submit Attendance')),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateNotesDialog(BuildContext context, CoachPlayerItem player) {
    final notesCtrl = TextEditingController(text: player.privateNotes);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Private Coach Notes for {name}', {'name': '${player.name}'})),
        content: TextField(
          controller: notesCtrl,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: ctx.tr('Enter internal notes about player fitness, strengths, areas of growth...'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
          ElevatedButton(
            onPressed: () async {
              final ds = ref.read(coachRemoteDataSourceProvider);
              await ds.updateCoachPlayerNotes(player.playerId, notesCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              _refreshAll();
            },
            child: Text(ctx.tr('Save Notes')),
          ),
        ],
      ),
    );
  }

  void _showAddPerformanceDialog(BuildContext context, CoachPlayerItem player) {
    double skill = 8;
    double fitness = 8;
    double tactical = 8;
    double discipline = 8;
    final strengthsCtrl = TextEditingController();
    final improveCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(ctx.tr('Performance Rating: {name}', {'name': '${player.name}'})),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(ctx.tr('Skill Level: {toInt}/10', {'toInt': '${skill.toInt()}'})),
                Slider(
                    value: skill,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => setDialogState(() => skill = v)),
                Text(ctx.tr('Fitness & Stamina: {toInt}/10', {'toInt': '${fitness.toInt()}'})),
                Slider(
                    value: fitness,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => setDialogState(() => fitness = v)),
                Text(ctx.tr('Tactical Sense: {toInt}/10', {'toInt': '${tactical.toInt()}'})),
                Slider(
                    value: tactical,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => setDialogState(() => tactical = v)),
                Text(ctx.tr('Discipline & Focus: {toInt}/10', {'toInt': '${discipline.toInt()}'})),
                Slider(
                    value: discipline,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => setDialogState(() => discipline = v)),
                TextField(
                  controller: strengthsCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Key Strengths')),
                ),
                TextField(
                  controller: improveCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Improvement Areas')),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
            ElevatedButton(
              onPressed: () async {
                final ds = ref.read(coachRemoteDataSourceProvider);
                await ds.addPlayerPerformance(player.playerId, {
                  'skillRating': skill,
                  'fitnessRating': fitness,
                  'tacticalRating': tactical,
                  'disciplineRating': discipline,
                  'overallRating': (skill + fitness + tactical + discipline) / 4,
                  'strengths': strengthsCtrl.text,
                  'improvementAreas': improveCtrl.text,
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _refreshAll();
              },
              child: Text(ctx.tr('Save Score')),
            ),
          ],
        ),
      ),
    );
  }

  void _showPlayerDetailsSheet(BuildContext context, CoachPlayerItem player) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  child: Text(player.name.isNotEmpty ? player.name[0].toUpperCase() : 'P'),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.name, style: AppTypography.h2),
                    Text(ctx.tr('{sport} Trainee', {'sport': '${player.sport}'}), style: AppTypography.caption),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Text('Contact: ${player.email.isNotEmpty ? player.email : 'N/A'}'),
            Text(ctx.tr('Attendance Rate: {attendanceRate}%', {'attendanceRate': '${player.attendanceRate}'})),
            Text(ctx.tr('Total Sessions: {sessionCount}', {'sessionCount': '${player.sessionCount}'})),
            const SizedBox(height: 12),
            Text(ctx.tr('Coach Notes:'), style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(player.privateNotes.isNotEmpty ? player.privateNotes : ctx.tr('No private notes yet.')),
          ],
        ),
      ),
    );
  }
}
