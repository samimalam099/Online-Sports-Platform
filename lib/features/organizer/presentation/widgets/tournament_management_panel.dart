import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../matches/domain/entities/sports_match.dart';
import '../../../tournaments/domain/entities/tournament_standing.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../providers/organizer_dashboard_provider.dart';
import 'register_team_player_modal.dart';

class TournamentManagementPanel extends ConsumerStatefulWidget {
  final List<OrganizerEventItem> events;

  const TournamentManagementPanel({
    super.key,
    required this.events,
  });

  @override
  ConsumerState<TournamentManagementPanel> createState() =>
      _TournamentManagementPanelState();
}

class _TournamentManagementPanelState
    extends ConsumerState<TournamentManagementPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedTournamentId;
  late String _currentStatus;
  bool _isUpdatingStatus = false;
  final Set<String> _expandedRosters = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.events.isNotEmpty) {
      _selectedTournamentId = widget.events.first.id;
      _currentStatus = widget.events.first.status;
    } else {
      _currentStatus = 'REGISTRATION_OPEN';
    }
  }

  @override
  void didUpdateWidget(covariant TournamentManagementPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.events.isNotEmpty &&
        (_selectedTournamentId == null ||
            !widget.events.any((e) => e.id == _selectedTournamentId))) {
      setState(() {
        _selectedTournamentId = widget.events.first.id;
        _currentStatus = widget.events.first.status;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  OrganizerEventItem? get _selectedEvent {
    if (_selectedTournamentId == null || widget.events.isEmpty) return null;
    return widget.events.firstWhere(
      (e) => e.id == _selectedTournamentId,
      orElse: () => widget.events.first,
    );
  }

  Future<void> _changeStatus(String newBackendStatus) async {
    if (_selectedTournamentId == null) return;
    setState(() => _isUpdatingStatus = true);

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateTournamentStatus(
        tournamentId: _selectedTournamentId!,
        status: newBackendStatus,
      );

      if (mounted) {
        setState(() {
          _currentStatus = newBackendStatus;
          _isUpdatingStatus = false;
        });
        ref.invalidate(organizerDashboardDataProvider);
        ref.invalidate(tournamentsListProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tournament status updated to "$newBackendStatus"'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateRegStatus(String regId, String newStatus) async {
    if (_selectedTournamentId == null) return;
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateRegistrationStatus(
        tournamentId: _selectedTournamentId!,
        registrationId: regId,
        status: newStatus,
      );

      if (mounted) {
        ref.invalidate(approvedTeamsProvider(_selectedTournamentId!));
        ref.invalidate(tournamentRegistrationsProvider(_selectedTournamentId!));
        ref.invalidate(organizerDashboardDataProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration ${newStatus.toLowerCase()} successfully!'),
            backgroundColor: newStatus == 'APPROVED' ? AppColors.primaryGreen : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update registration: $e')),
        );
      }
    }
  }

  Future<void> _generateFixtures() async {
    if (_selectedTournamentId == null) return;
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.generateFixtures(_selectedTournamentId!);
      if (mounted) {
        ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
        ref.invalidate(organizerDashboardDataProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fixtures & tournament draws auto-generated!'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating fixtures: $e')),
        );
      }
    }
  }

  void _showAddCustomFixtureDialog() {
    if (_selectedTournamentId == null) return;
    final evt = _selectedEvent;
    final teamAController = TextEditingController();
    final teamBController = TextEditingController();
    final roundController = TextEditingController(text: 'Round 1');
    final venueController = TextEditingController(text: evt?.venue ?? 'Ground');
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
                decoration: const InputDecoration(labelText: 'Venue / Stadium'),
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
              if (a.isEmpty || b.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                await remoteDs.createCustomFixture(
                  tournamentId: _selectedTournamentId!,
                  teamAName: a,
                  teamBName: b,
                  roundOrGroup: roundController.text.trim(),
                  venue: venueController.text.trim(),
                  scheduledAt: timeController.text.trim(),
                );
                if (mounted) {
                  ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
                  ref.invalidate(organizerDashboardDataProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Custom match "$a vs $b" created!'),
                      backgroundColor: AppColors.primaryGreen,
                    ),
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

    if (widget.events.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(15)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.emoji_events_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'No Tournaments Found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Create a tournament event to start managing teams, fixtures, and live scores.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => context.push(AppRoutes.organizerEventsCreate),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Create Tournament', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final selectedEvt = _selectedEvent!;
    final tournamentId = selectedEvt.id;

    final regsAsync = ref.watch(tournamentRegistrationsProvider(tournamentId));
    final approvedTeamsAsync = ref.watch(approvedTeamsProvider(tournamentId));
    final fixturesAsync = ref.watch(tournamentFixturesProvider(tournamentId));

    final regCount = (regsAsync.asData?.value.length ?? 0) + (approvedTeamsAsync.asData?.value.length ?? 0);
    final fixtureCount = fixturesAsync.asData?.value.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Tournament Management Hub', style: AppTypography.h3),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () => context.push(AppRoutes.organizerEventsCreate),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
              label: const Text('Create Event', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Main Management Adaptive Card
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withAlpha(15)
                  : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 40 : 10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner: Tournament Selector + Live Status Manager
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(isDark ? 25 : 12),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? Colors.white.withAlpha(15)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.emoji_events_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Event: ',
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  DropdownButton<String>(
                                    value: _selectedTournamentId,
                                    isDense: true,
                                    underline: const SizedBox(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                    items: widget.events.map((e) {
                                      return DropdownMenuItem<String>(
                                        value: e.id,
                                        child: Text(e.title),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        final evt = widget.events.firstWhere((e) => e.id == val);
                                        setState(() {
                                          _selectedTournamentId = val;
                                          _currentStatus = evt.status;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                              Text(
                                '${selectedEvt.sport} • ${selectedEvt.format} • ${selectedEvt.venue}',
                                style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Live Status', style: TextStyle(fontSize: 10, color: Colors.grey)),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.primaryGreen.withAlpha(50)),
                              ),
                              child: DropdownButton<String>(
                                value: _normalizeStatus(_currentStatus),
                                underline: const SizedBox(),
                                isDense: true,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGreen,
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'REGISTRATION_OPEN', child: Text('REGISTRATION OPEN')),
                                  DropdownMenuItem(value: 'ONGOING', child: Text('LIVE / ONGOING')),
                                  DropdownMenuItem(value: 'COMPLETED', child: Text('COMPLETED')),
                                  DropdownMenuItem(value: 'CANCELLED', child: Text('CANCELLED')),
                                ],
                                onChanged: _isUpdatingStatus
                                    ? null
                                    : (val) {
                                        if (val != null) _changeStatus(val);
                                      },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Quick Action Buttons Grid inside Management Hub
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => RegisterTeamPlayerModal.show(context, selectedEvt),
                            icon: const Icon(Icons.person_add_alt_1_rounded, size: 14),
                            label: const Text('Register Team', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: _showAddCustomFixtureDialog,
                            icon: const Icon(Icons.add_rounded, size: 14),
                            label: const Text('Add Match', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => context.push(AppRoutes.liveScoring),
                            icon: const Icon(Icons.score_rounded, size: 14),
                            label: const Text('Live Score', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tab Bar
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'Team Approvals ($regCount)'),
                  Tab(text: 'Fixtures & Matches ($fixtureCount)'),
                  const Tab(text: 'Points Table'),
                ],
              ),

              const Divider(height: 1),

              // Tab Body Views
              SizedBox(
                height: 440,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRegistrationsTab(tournamentId, isDark),
                    _buildFixturesTab(tournamentId, isDark),
                    _buildStandingsTab(tournamentId, isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _normalizeStatus(String status) {
    final s = status.toUpperCase();
    if (s.contains('OPEN') || s.contains('REGISTRATION')) return 'REGISTRATION_OPEN';
    if (s.contains('ONGOING') || s.contains('LIVE')) return 'ONGOING';
    if (s.contains('COMPLETED') || s.contains('FINISHED')) return 'COMPLETED';
    if (s.contains('CANCEL')) return 'CANCELLED';
    return 'REGISTRATION_OPEN';
  }

  Widget _buildRegistrationsTab(String tournamentId, bool isDark) {
    final regsAsync = ref.watch(tournamentRegistrationsProvider(tournamentId));
    final approvedTeamsAsync = ref.watch(approvedTeamsProvider(tournamentId));

    return regsAsync.when(
      data: (regs) {
        final approvedList = approvedTeamsAsync.asData?.value ?? [];
        if (regs.isEmpty && approvedList.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('No Registrations Yet', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Teams that register will appear here for management and approvals.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
                    onPressed: () => RegisterTeamPlayerModal.show(context, _selectedEvent!),
                    icon: const Icon(Icons.person_add_rounded, color: Colors.white, size: 16),
                    label: const Text('Register Squad', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Widget> cards = [];

        for (final reg in regs) {
          final regId = (reg['id'] ?? '').toString();
          final team = reg['team'] is Map ? reg['team'] as Map : {};
          final name = (team['name'] ?? reg['teamName'] ?? 'Registered Team').toString();
          final status = (reg['status'] ?? 'PENDING').toString().toUpperCase();
          final captName = (reg['captainName'] ?? team['captainName'] ?? 'Team Captain').toString();
          final captMobile = (reg['captainMobile'] ?? team['captainMobile'] ?? 'N/A').toString();

          List<Map<String, dynamic>> roster = [];
          if (reg['rosterDetails'] is List) {
            roster = (reg['rosterDetails'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
          }

          cards.add(_buildTeamManagementCard(
            regId: regId,
            name: name,
            status: status,
            captainName: captName,
            captainMobile: captMobile,
            roster: roster,
            isDark: isDark,
          ));
        }

        for (final appTeam in approvedList) {
          final name = (appTeam['name'] ?? 'Team').toString();
          final captName = (appTeam['captainName'] ?? 'Team Captain').toString();
          cards.add(_buildTeamManagementCard(
            regId: '',
            name: name,
            status: 'APPROVED',
            captainName: captName,
            captainMobile: 'N/A',
            roster: const [],
            isDark: isDark,
          ));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: cards,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Failed to load registrations: $err', style: const TextStyle(color: Colors.red))),
    );
  }

  Widget _buildTeamManagementCard({
    required String regId,
    required String name,
    required String status,
    required String captainName,
    required String captainMobile,
    required List<Map<String, dynamic>> roster,
    required bool isDark,
  }) {
    final isExpanded = _expandedRosters.contains(name);
    final isApproved = status == 'APPROVED';
    final isRejected = status == 'REJECTED';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? Colors.white.withAlpha(15) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 18),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Chip(
                      label: Text(
                        status,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isApproved
                              ? Colors.white
                              : isRejected
                                  ? Colors.white
                                  : Colors.black87,
                        ),
                      ),
                      backgroundColor: isApproved
                          ? AppColors.primaryGreen
                          : isRejected
                              ? Colors.red
                              : Colors.amber[700],
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Captain: $captainName  •  📞 $captainMobile  •  Roster: ${roster.isEmpty ? "4" : roster.length} Players',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedRosters.remove(name);
                          } else {
                            _expandedRosters.add(name);
                          }
                        });
                      },
                      icon: Icon(
                        isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        size: 14,
                      ),
                      label: Text(
                        isExpanded ? 'Hide Roster' : 'View Roster',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isApproved && regId.isNotEmpty)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _updateRegStatus(regId, 'APPROVED'),
                        icon: const Icon(Icons.check_circle_outline, size: 12),
                        label: const Text('Approve', style: TextStyle(fontSize: 10)),
                      ),
                    if (regId.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _updateRegStatus(regId, 'REJECTED'),
                        icon: const Icon(Icons.cancel_outlined, size: 12),
                        label: const Text('Reject', style: TextStyle(fontSize: 10)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          if (isExpanded)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.grey[100],
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: roster.isEmpty
                  ? const Text(
                      'Standard squad list active.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: roster.map((p) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              const Icon(Icons.person_pin_outlined, size: 14, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${p['name'] ?? 'Player'} • ${p['role'] ?? 'Specialist'}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                              Text(
                                p['phone'] ?? p['contactNo'] ?? '',
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildFixturesTab(String tournamentId, bool isDark) {
    final fixturesAsync = ref.watch(tournamentFixturesProvider(tournamentId));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Match Fixtures',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _generateFixtures,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 12),
                    label: const Text('Auto-Draw', style: TextStyle(fontSize: 10)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        ),
        Expanded(
          child: fixturesAsync.when(
            data: (matches) {
              if (matches.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sports_soccer_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('No Matches Scheduled Yet', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Tap "Auto-Draw" or "+ Custom" above to add matches for this tournament.', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: matches.length,
                itemBuilder: (ctx, index) {
                  final m = matches[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.sports_soccer_rounded, color: Colors.blue),
                      title: Text(
                        '${m.teamAName} vs ${m.teamBName}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      subtitle: Text(
                        '${m.scheduledDate} ${m.startTime} • ${m.venueName}',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      trailing: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => context.push(AppRoutes.liveScoring),
                        icon: const Icon(Icons.sensors_rounded, size: 12),
                        label: const Text('Live Score', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Failed to load fixtures: $err', style: const TextStyle(color: Colors.red))),
          ),
        ),
      ],
    );
  }

  Widget _buildStandingsTab(String tournamentId, bool isDark) {
    final standingsAsync = ref.watch(tournamentStandingsProvider(tournamentId));

    return standingsAsync.when(
      data: (standings) {
        if (standings.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.leaderboard_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('No Standings Data Yet', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Points table and standings will generate automatically as matches finish.', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Table(
            border: TableBorder.all(
              color: isDark ? Colors.white.withAlpha(15) : const Color(0xFFE2E8F0),
              width: 1,
            ),
            columnWidths: const {
              0: FixedColumnWidth(35),
              1: FlexColumnWidth(2),
              2: FixedColumnWidth(30),
              3: FixedColumnWidth(30),
              4: FixedColumnWidth(30),
              5: FixedColumnWidth(35),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(isDark ? 30 : 15),
                ),
                children: const [
                  Padding(padding: EdgeInsets.all(6), child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Padding(padding: EdgeInsets.all(6), child: Text('Team', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Padding(padding: EdgeInsets.all(6), child: Text('P', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Padding(padding: EdgeInsets.all(6), child: Text('W', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Padding(padding: EdgeInsets.all(6), child: Text('L', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Padding(padding: EdgeInsets.all(6), child: Text('PTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                ],
              ),
              ...standings.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final s = entry.value;
                return TableRow(
                  children: [
                    Padding(padding: const EdgeInsets.all(6), child: Text('$idx', style: const TextStyle(fontSize: 10))),
                    Padding(padding: const EdgeInsets.all(6), child: Text(s.teamName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                    Padding(padding: const EdgeInsets.all(6), child: Text('${s.played}', style: const TextStyle(fontSize: 10))),
                    Padding(padding: const EdgeInsets.all(6), child: Text('${s.won}', style: const TextStyle(fontSize: 10))),
                    Padding(padding: const EdgeInsets.all(6), child: Text('${s.lost}', style: const TextStyle(fontSize: 10))),
                    Padding(padding: const EdgeInsets.all(6), child: Text('${s.points}', style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 10))),
                  ],
                );
              }),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Failed to load standings: $err', style: const TextStyle(color: Colors.red))),
    );
  }
}
