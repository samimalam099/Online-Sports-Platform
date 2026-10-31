import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../providers/organizer_dashboard_provider.dart';
import 'live_points_table_modal.dart';
import 'register_team_player_modal.dart';

class EventDetailsModal extends ConsumerStatefulWidget {
  final OrganizerEventItem event;

  const EventDetailsModal({
    super.key,
    required this.event,
  });

  static Future<void> show(BuildContext context, OrganizerEventItem event) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EventDetailsModal(event: event),
    );
  }

  @override
  ConsumerState<EventDetailsModal> createState() => _EventDetailsModalState();
}

class _EventDetailsModalState extends ConsumerState<EventDetailsModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _currentStatus;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _currentStatus = widget.event.status;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('open') || s.contains('registration')) {
      return AppColors.primaryGreen;
    } else if (s.contains('upcoming')) {
      return Colors.blue;
    } else if (s.contains('live') || s.contains('ongoing')) {
      return Colors.red;
    } else if (s.contains('completed')) {
      return Colors.teal;
    } else if (s.contains('cancel')) {
      return Colors.grey;
    }
    return Colors.orange;
  }

  Future<void> _updateStatus(String newBackendStatus, String label) async {
    setState(() => _isProcessing = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateTournamentStatus(
        tournamentId: widget.event.id,
        status: newBackendStatus,
      );
      if (mounted) {
        setState(() {
          _currentStatus = label;
          _isProcessing = false;
        });
        ref.invalidate(organizerDashboardDataProvider);
        ref.invalidate(tournamentsListProvider);
        ref.invalidate(tournamentDetailsProvider(widget.event.id));
        ref.invalidate(tournamentRegistrationsProvider(widget.event.id));
        ref.invalidate(approvedTeamsProvider(widget.event.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status updated to "$label"')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  Future<void> _generateFixtures() async {
    setState(() => _isProcessing = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.generateFixtures(widget.event.id);
      if (mounted) {
        setState(() => _isProcessing = false);
        ref.invalidate(tournamentFixturesProvider(widget.event.id));
        ref.invalidate(organizerDashboardDataProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tournament draw & fixtures auto-generated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating fixtures: $e')),
        );
      }
    }
  }

  void _showAddCustomFixtureDialog() {
    final teamAController = TextEditingController();
    final teamBController = TextEditingController();
    final roundController = TextEditingController(text: 'Round 1');
    final venueController = TextEditingController(text: widget.event.venue);
    final timeController = TextEditingController(text: 'Tomorrow 10:00 AM');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Match Fixture'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: teamAController,
                decoration: const InputDecoration(labelText: 'Team A Name *'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: teamBController,
                decoration: const InputDecoration(labelText: 'Team B Name *'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: roundController,
                decoration: const InputDecoration(labelText: 'Round / Group'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: venueController,
                decoration: const InputDecoration(labelText: 'Venue / Ground'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: timeController,
                decoration: const InputDecoration(labelText: 'Scheduled Time'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final a = teamAController.text.trim();
              final b = teamBController.text.trim();
              if (a.isEmpty || b.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter both team names')),
                );
                return;
              }
              Navigator.pop(ctx);
              try {
                final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                await remoteDs.createCustomFixture(
                  tournamentId: widget.event.id,
                  teamAName: a,
                  teamBName: b,
                  roundOrGroup: roundController.text.trim(),
                  venue: venueController.text.trim(),
                  scheduledAt: timeController.text.trim(),
                );
                if (mounted) {
                  ref.invalidate(tournamentFixturesProvider(widget.event.id));
                  ref.invalidate(organizerDashboardDataProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Custom match fixture "$a vs $b" created!')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error creating fixture: $e')),
                  );
                }
              }
            },
            child: const Text('Create Match'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _getStatusColor(_currentStatus);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(80),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Modal Top Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${widget.event.sport} • ${widget.event.format}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withAlpha(60)),
                  ),
                  child: Text(
                    _currentStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Quick Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () {
                      RegisterTeamPlayerModal.show(context, widget.event);
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                    label: const Text('Register Team/Player',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0E395B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () {
                      LivePointsTableModal.show(context, widget.event);
                    },
                    icon: const Icon(Icons.leaderboard_rounded, size: 16),
                    label: const Text('Live Points Table',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),

          // Tab Bar
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Overview & Info'),
              Tab(text: 'Teams & Players'),
              Tab(text: 'Matches & Scores'),
            ],
          ),

          // Tab Body Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(isDark),
                _buildTeamsTab(isDark),
                _buildMatchesTab(isDark),
              ],
            ),
          ),

          // Action Buttons Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? Colors.white.withAlpha(12)
                      : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.organizerEventsCreate);
                    },
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Edit Event'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () {
                            _showManageOptionsDialog(context);
                          },
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.settings_suggest_rounded, size: 18),
                    label: const Text('Manage Settings'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildInfoChip(
                Icons.calendar_month_rounded,
                'Dates',
                widget.event.date,
                Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                Icons.location_on_outlined,
                'Venue',
                widget.event.venue,
                Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                Icons.groups_rounded,
                'Total Squads',
                '${widget.event.teamsCount} Registered Teams',
                Colors.purple,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                Icons.sports_soccer_rounded,
                'Match Format',
                widget.event.format,
                AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Text('Event Regulations & Status', style: AppTypography.h3),
          const SizedBox(height: 10),

          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.verified_user_outlined,
                        color: AppColors.primaryGreen),
                    title: const Text('Organizer Verification'),
                    subtitle: const Text('PlayXera Verified Official Event'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading:
                        const Icon(Icons.gavel_rounded, color: Colors.orange),
                    title: const Text('Tournament Rules'),
                    subtitle:
                        const Text('Standard Official League Rules Applied'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(
      IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(40)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(
                    value,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamsTab(bool isDark) {
    final approvedTeamsAsync =
        ref.watch(approvedTeamsProvider(widget.event.id));
    final registrationsAsync =
        ref.watch(tournamentRegistrationsProvider(widget.event.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Team & Player Roster',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () {
                RegisterTeamPlayerModal.show(context, widget.event);
              },
              icon: const Icon(Icons.person_add_rounded, size: 14),
              label:
                  const Text('Register Entry', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        registrationsAsync.when(
          data: (regs) {
            final approvedList = approvedTeamsAsync.asData?.value ?? [];
            if (regs.isEmpty && approvedList.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  children: [
                    Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('No Registered Teams Yet',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 4),
                    Text(
                        'Teams that register for this event will appear here.',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              );
            }

            final List<Widget> items = [];

            for (final reg in regs) {
              final regId = (reg['id'] ?? '').toString();
              final teamName =
                  (reg['team']?['name'] ?? reg['teamName'] ?? 'Team').toString();
              final captainName = (reg['team']?['captainName'] ??
                      reg['captainName'] ??
                      'Captain')
                  .toString();
              final isApproved =
                  (reg['status'] ?? '').toString().toUpperCase() == 'APPROVED';

              items.add(_buildTeamCard(
                regId: regId,
                name: teamName,
                roster: 'Captain: $captainName',
                isApproved: isApproved,
              ));
            }

            for (final appTeam in approvedList) {
              final name = (appTeam['name'] ?? 'Team').toString();
              final captain = (appTeam['captainName'] ?? 'Official Captain').toString();
              items.add(_buildTeamCard(
                regId: '',
                name: name,
                roster: 'Captain: $captain',
                isApproved: true,
              ));
            }

            return Column(children: items);
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => Center(
            child: Text('Failed to load registered teams: $err',
                style: const TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
  }

  Widget _buildTeamCard({
    required String regId,
    required String name,
    required String roster,
    required bool isApproved,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.groups_rounded, color: Colors.purple),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(roster),
        trailing: isApproved
            ? const Chip(
                label: Text('Approved',
                    style: TextStyle(color: Colors.white, fontSize: 10)),
                backgroundColor: AppColors.primaryGreen,
              )
            : ElevatedButton(
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.amber[800]),
                onPressed: () async {
                  try {
                    final remoteDs =
                        ref.read(tournamentRemoteDataSourceProvider);
                    await remoteDs.updateRegistrationStatus(
                      tournamentId: widget.event.id,
                      registrationId: regId,
                      status: 'APPROVED',
                    );
                    if (mounted) {
                      ref.invalidate(approvedTeamsProvider(widget.event.id));
                      ref.invalidate(
                          tournamentRegistrationsProvider(widget.event.id));
                      ref.invalidate(organizerDashboardDataProvider);
                      ref.invalidate(tournamentsListProvider);
        ref.invalidate(tournamentDetailsProvider(widget.event.id));
        ref.invalidate(tournamentRegistrationsProvider(widget.event.id));
        ref.invalidate(approvedTeamsProvider(widget.event.id));
                      ref.invalidate(tournamentDetailsProvider(widget.event.id));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Approved team "$name"')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error approving team: $e')),
                      );
                    }
                  }
                },
                child: const Text('Approve',
                    style: TextStyle(color: Colors.white, fontSize: 11)),
              ),
      ),
    );
  }

  Widget _buildMatchesTab(bool isDark) {
    final fixturesAsync =
        ref.watch(tournamentFixturesProvider(widget.event.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Live Match Feed & Fixtures',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _generateFixtures,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 12),
                  label: const Text('Auto-Draw',
                      style: TextStyle(fontSize: 10)),
                ),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _showAddCustomFixtureDialog,
                  icon: const Icon(Icons.add_rounded, size: 12),
                  label: const Text('+ Custom', style: TextStyle(fontSize: 10)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        fixturesAsync.when(
          data: (matches) {
            if (matches.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  children: [
                    Icon(Icons.sports_soccer_outlined,
                        size: 48, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('No Matches Scheduled Yet',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 4),
                    Text(
                        'Tap "Auto-Draw" to create tournament brackets or "+ Custom" to add matches.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center),
                  ],
                ),
              );
            }
            return Column(
              children: matches
                  .map((m) => _buildMatchItem(
                        m.id,
                        '${m.teamAName} vs ${m.teamBName}',
                        '${m.scheduledDate} ${m.startTime}',
                        m.venueName,
                      ))
                  .toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => Center(
            child: Text('Failed to load matches: $err',
                style: const TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchItem(String matchId, String matchTitle, String date, String venue) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.sports_soccer_rounded, color: Colors.blue),
        title: Text(matchTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle:
            Text('$date • $venue', style: const TextStyle(fontSize: 11)),
        trailing: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () {
            Navigator.pop(context);
            context.push(AppRoutes.liveScoring.replaceAll(':id', matchId));
          },
          icon: const Icon(Icons.sensors_rounded, size: 14),
          label: const Text('Live Score',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  void _showManageOptionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Manage Event Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_circle_outline,
                  color: AppColors.primaryGreen),
              title: const Text('Open Registration'),
              subtitle: const Text('Status: REGISTRATION_OPEN'),
              onTap: () {
                Navigator.pop(ctx);
                _updateStatus('REGISTRATION_OPEN', 'Registration Open');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bolt, color: Colors.red),
              title: const Text('Mark Event Live / Ongoing'),
              subtitle: const Text('Status: ONGOING'),
              onTap: () {
                Navigator.pop(ctx);
                _updateStatus('ONGOING', 'Live');
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline,
                  color: Colors.blue),
              title: const Text('Mark Completed'),
              subtitle: const Text('Status: COMPLETED'),
              onTap: () {
                Navigator.pop(ctx);
                _updateStatus('COMPLETED', 'Completed');
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel_outlined, color: Colors.grey),
              title: const Text('Cancel Tournament'),
              subtitle: const Text('Status: CANCELLED'),
              onTap: () {
                Navigator.pop(ctx);
                _updateStatus('CANCELLED', 'Cancelled');
              },
            ),
          ],
        ),
      ),
    );
  }
}
