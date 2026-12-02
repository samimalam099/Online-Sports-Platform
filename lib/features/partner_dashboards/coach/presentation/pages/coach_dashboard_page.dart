import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../core/utils/navigation_utils.dart';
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

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(coachDashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.workspaceSelection),
        title: Text(context.tr('Coach Dashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh Data'),
            onPressed: _refreshAll,
          ),
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: context.tr('Switch Workspace'),
            onPressed: () => context.push(AppRoutes.workspaceSelection),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(icon: Icon(Icons.dashboard_rounded), text: context.tr('Overview')),
            Tab(icon: Icon(Icons.people_rounded), text: context.tr('My Players')),
            Tab(icon: Icon(Icons.event_note_rounded), text: context.tr('Sessions')),
            Tab(icon: Icon(Icons.assignment_rounded), text: context.tr('Plans & Requests')),
          ],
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
        backgroundColor: Colors.orange,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OVERVIEW TAB
  // ---------------------------------------------------------------------------
  Widget _buildOverviewTab(
      BuildContext context, dynamic currentUser, AsyncValue<CoachDashboardStats> statsAsync) {
    return SingleChildScrollView(
      padding: AppSpacing.insetAllLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade700, Colors.deepOrange.shade900],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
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
                      ? const Icon(Icons.sports_rounded, color: Colors.white, size: 28)
                      : null,
                ),
                AppSpacing.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser?.name ?? context.tr('Head Coach'),
                        style: AppTypography.h2.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr('Sports Platform Certified Coach'),
                        style: AppTypography.caption.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_note_rounded, color: Colors.white),
                  onPressed: () => context.push(AppRoutes.profileSetup),
                ),
              ],
            ),
          ),
          AppSpacing.gapLg,

          // Stats Grid
          Text(context.tr('Key Metrics'), style: AppTypography.h2),
          AppSpacing.gapSm,

          statsAsync.when(
            data: (stats) => GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _buildStatCard('Active Trainees', '${stats.totalPlayers} Players',
                    Icons.groups_rounded, Colors.blue),
                _buildStatCard("Today's Sessions", '${stats.todaysSessions} Active',
                    Icons.event_available_rounded, Colors.orange),
                _buildStatCard('Pending Requests', '${stats.pendingRequests} New',
                    Icons.person_add_rounded, Colors.amber),
                _buildStatCard('Attendance Rate', '${stats.attendanceRate.toStringAsFixed(1)}%',
                    Icons.check_circle_rounded, Colors.green),
                _buildStatCard('Upcoming Sessions', '${stats.upcomingSessions}',
                    Icons.schedule_rounded, Colors.purple),
                _buildStatCard(
                    'Monthly Earnings',
                    '₹${(stats.monthlyEarningsInPaise / 100).toStringAsFixed(0)}',
                    Icons.payments_rounded,
                    Colors.teal),
              ],
            ),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Container(
              padding: const EdgeInsets.all(16),
              color: Colors.red.shade50,
              child: Text(context.tr('Failed to load metrics: {err}', {'err': '$err'}),
                  style: const TextStyle(color: Colors.red)),
            ),
          ),
          AppSpacing.gapLg,

          // Quick Actions
          Text(context.tr('Quick Operations'), style: AppTypography.h2),
          AppSpacing.gapSm,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ActionChip(
                avatar: const Icon(Icons.person_add_outlined, size: 18),
                label: Text(context.tr('Requests')),
                onPressed: () => _tabController.animateTo(3),
              ),
              ActionChip(
                avatar: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: Text(context.tr('Add Session')),
                onPressed: () => _showCreateSessionModal(context),
              ),
              ActionChip(
                avatar: const Icon(Icons.note_add_outlined, size: 18),
                label: Text(context.tr('Add Plan')),
                onPressed: () => _showCreatePlanModal(context),
              ),
              ActionChip(
                avatar: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(context.tr('Manage Availability')),
                onPressed: () => context.push(AppRoutes.coachAvailability),
              ),
              ActionChip(
                avatar: const Icon(Icons.payments_outlined, size: 18),
                label: Text(context.tr('Earnings')),
                onPressed: () => context.push(AppRoutes.coachEarnings),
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
      error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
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
      error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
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
            error: (err, _) => Text(context.tr('Error loading requests: {err}', {'err': '$err'})),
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
            error: (err, _) => Text(context.tr('Error loading plans: {err}', {'err': '$err'})),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------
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
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Session Title (e.g. Morning Drill)')),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sportCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('Sport')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: mode,
                        items: [
                          DropdownMenuItem(value: 'OFFLINE', child: Text(ctx.tr('Offline (On-Court)'))),
                          DropdownMenuItem(value: 'ONLINE', child: Text(ctx.tr('Online Video Session'))),
                        ],
                        onChanged: (val) => setModalState(() => mode = val!),
                        decoration: InputDecoration(labelText: ctx.tr('Mode')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dateCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('Date (YYYY-MM-DD)')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('Start Time')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: endCtrl,
                        decoration: InputDecoration(labelText: ctx.tr('End Time')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: locCtrl,
                  decoration: InputDecoration(
                      labelText: mode == 'ONLINE' ? ctx.tr('Meeting Link (Zoom/Google Meet)') : ctx.tr('Venue / Location')),
                ),
                const SizedBox(height: 8),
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
