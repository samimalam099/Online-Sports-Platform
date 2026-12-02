import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../matches/domain/entities/match_enums.dart';
import '../../../tournaments/domain/entities/tournament_standing.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../providers/organizer_dashboard_provider.dart';

import '../../../../core/localization/app_localizations.dart';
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
        if (_selectedTournamentId != null) {
          ref.invalidate(tournamentDetailsProvider(_selectedTournamentId!));
          ref.invalidate(tournamentRegistrationsProvider(_selectedTournamentId!));
          ref.invalidate(approvedTeamsProvider(_selectedTournamentId!));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Tournament status updated to "{newBackendStatus}"', {'newBackendStatus': '$newBackendStatus'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to update status: {e}', {'e': '$e'})),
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
            content: Text(context.tr('Registration {toLowerCase} successfully!', {'toLowerCase': '${newStatus.toLowerCase()}'})),
            backgroundColor: newStatus == 'APPROVED' ? AppColors.primaryGreen : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to update registration: {e}', {'e': '$e'}))),
        );
      }
    }
  }

  Future<void> _generateFixtures() async {
    if (_selectedTournamentId == null) return;
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final res = await remoteDs.generateFixtures(_selectedTournamentId!);
      if (mounted) {
        ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
        ref.invalidate(organizerDashboardDataProvider);
        final msg = res['message']?.toString() ?? 'Match fixtures generated successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg.startsWith('🎉') ? msg : '🎉 $msg'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Error generating fixtures: {e}', {'e': '$e'})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddCustomFixtureDialog() {
    if (_selectedTournamentId == null) return;
    final evt = _selectedEvent;

    // Collect available registered & approved teams
    final approvedList = ref.read(approvedTeamsProvider(_selectedTournamentId!)).asData?.value ?? [];

    if (approvedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('No approved teams available. Please approve registered teams first.'))),
      );
      return;
    }

    String selectedTeamAId = approvedList.first['id'].toString();
    String selectedTeamBId = approvedList.length > 1 ? approvedList[1]['id'].toString() : approvedList.first['id'].toString();

    final roundController = TextEditingController(text: 'Round 1');
    final venueController = TextEditingController(text: evt?.venue ?? 'VIT Stadium');
    final timeController = TextEditingController(text: DateTime.now().add(const Duration(days: 1)).toIso8601String().substring(0, 16).replaceAll('T', ' '));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sbContext, setDialogState) {
          final awayOptions = approvedList.where((t) => t['id'].toString() != selectedTeamAId).toList();
          if (awayOptions.isNotEmpty && !awayOptions.any((t) => t['id'].toString() == selectedTeamBId)) {
            selectedTeamBId = awayOptions.first['id'].toString();
          }

          return AlertDialog(
            title: Text(ctx.tr('Add Match Fixture'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ctx.tr('Select Home Team:'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButton<String>(
                      value: selectedTeamAId,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: approvedList.map((t) {
                        final name = (t['name'] ?? (t['team'] is Map ? (t['team'] as Map)['name'] : null) ?? t['teamName'] ?? '').toString();
                        final displayName = (name.isEmpty || name == 'null') ? 'Team ${t['id']}' : name;
                        return DropdownMenuItem(value: t['id'].toString(), child: Text(displayName, style: const TextStyle(fontSize: 13)));
                      }).toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setDialogState(() {
                          selectedTeamAId = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(ctx.tr('Select Away Team:'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButton<String>(
                      value: selectedTeamBId,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: awayOptions.map((t) {
                        final name = (t['name'] ?? (t['team'] is Map ? (t['team'] as Map)['name'] : null) ?? t['teamName'] ?? '').toString();
                        final displayName = (name.isEmpty || name == 'null') ? 'Team ${t['id']}' : name;
                        return DropdownMenuItem(value: t['id'].toString(), child: Text(displayName, style: const TextStyle(fontSize: 13)));
                      }).toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setDialogState(() {
                          selectedTeamBId = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roundController,
                    decoration: InputDecoration(labelText: ctx.tr('Round / Group'), isDense: true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: venueController,
                    decoration: InputDecoration(labelText: ctx.tr('Venue / Stadium'), isDense: true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: timeController,
                    decoration: InputDecoration(labelText: ctx.tr('Scheduled Time'), isDense: true),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('Cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (selectedTeamAId == selectedTeamBId) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(ctx.tr('Home and Away teams must be different'))),
                    );
                    return;
                  }
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(ctx);
                  try {
                    final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                    await remoteDs.createCustomFixture(
                      tournamentId: _selectedTournamentId!,
                      teamAName: '',
                      teamBName: '',
                      teamAId: selectedTeamAId,
                      teamBId: selectedTeamBId,
                      roundOrGroup: roundController.text.trim(),
                      venue: venueController.text.trim(),
                      scheduledAt: timeController.text.trim(),
                    );
                    if (mounted) {
                      ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
                      ref.invalidate(organizerDashboardDataProvider);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Match fixture created successfully!')),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(ctx.tr('Error creating fixture: {e}', {'e': '$e'}))),
                      );
                    }
                  }
                },
                child: Text(ctx.tr('Create Match'), style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditFixtureDialog(dynamic m) {
    if (_selectedTournamentId == null) return;

    final approvedList = ref.read(approvedTeamsProvider(_selectedTournamentId!)).asData?.value ?? [];

    String selectedTeamAId = (m.teamAId ?? '').toString();
    String selectedTeamBId = (m.teamBId ?? '').toString();

    if (approvedList.isNotEmpty && !approvedList.any((t) => t['id'].toString() == selectedTeamAId)) {
      selectedTeamAId = approvedList.first['id'].toString();
    }
    if (approvedList.length > 1 && !approvedList.any((t) => t['id'].toString() == selectedTeamBId)) {
      selectedTeamBId = approvedList.where((t) => t['id'].toString() != selectedTeamAId).first['id'].toString();
    }

    final venueController = TextEditingController(text: m.venueName ?? '');
    final timeController = TextEditingController(text: '${m.scheduledDate} ${m.startTime}'.trim());

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sbContext, setDialogState) {
          final awayOptions = approvedList.where((t) => t['id'].toString() != selectedTeamAId).toList();

          return AlertDialog(
            title: Text(ctx.tr('Edit Match Fixture'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (approvedList.isNotEmpty) ...[
                    Text(ctx.tr('Select Home Team:'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButton<String>(
                        value: approvedList.any((t) => t['id'].toString() == selectedTeamAId) ? selectedTeamAId : null,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: approvedList.map((t) {
                          final name = (t['name'] ?? (t['team'] is Map ? (t['team'] as Map)['name'] : null) ?? t['teamName'] ?? '').toString();
                          final displayName = (name.isEmpty || name == 'null') ? 'Team ${t['id']}' : name;
                          return DropdownMenuItem(value: t['id'].toString(), child: Text(displayName, style: const TextStyle(fontSize: 13)));
                        }).toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          setDialogState(() => selectedTeamAId = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(ctx.tr('Select Away Team:'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButton<String>(
                        value: awayOptions.any((t) => t['id'].toString() == selectedTeamBId) ? selectedTeamBId : null,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: awayOptions.map((t) {
                          final name = (t['name'] ?? (t['team'] is Map ? (t['team'] as Map)['name'] : null) ?? t['teamName'] ?? '').toString();
                          final displayName = (name.isEmpty || name == 'null') ? 'Team ${t['id']}' : name;
                          return DropdownMenuItem(value: t['id'].toString(), child: Text(displayName, style: const TextStyle(fontSize: 13)));
                        }).toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          setDialogState(() => selectedTeamBId = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: venueController,
                    decoration: InputDecoration(labelText: ctx.tr('Venue / Stadium'), isDense: true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: timeController,
                    decoration: InputDecoration(labelText: ctx.tr('Scheduled Time'), isDense: true),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('Cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(ctx);
                  try {
                    final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                    await remoteDs.updateFixture(
                      tournamentId: _selectedTournamentId!,
                      matchId: m.id,
                      teamAId: approvedList.isNotEmpty ? selectedTeamAId : null,
                      teamBId: approvedList.isNotEmpty ? selectedTeamBId : null,
                      venue: venueController.text.trim(),
                      scheduledAt: timeController.text.trim(),
                    );
                    if (mounted) {
                      ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
                      ref.invalidate(organizerDashboardDataProvider);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Match fixture updated successfully!')),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(ctx.tr('Error updating fixture: {e}', {'e': '$e'}))),
                      );
                    }
                  }
                },
                child: Text(ctx.tr('Save Changes'), style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteFixture(dynamic m) {
    if (_selectedTournamentId == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text(ctx.tr('Delete Match Fixture'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Text(
          ctx.tr('Are you sure you want to delete this fixture ({teamAName} vs {teamBName})? This action cannot be undone.', {'teamAName': '${m.teamAName}', 'teamBName': '${m.teamBName}'}),
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(ctx);
              try {
                final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                await remoteDs.deleteFixture(
                  tournamentId: _selectedTournamentId!,
                  matchId: m.id,
                );
                if (mounted) {
                  ref.invalidate(tournamentFixturesProvider(_selectedTournamentId!));
                  ref.invalidate(organizerDashboardDataProvider);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(ctx.tr('Match fixture deleted successfully!')),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(ctx.tr('Failed to delete fixture: {e}', {'e': '$e'}))),
                  );
                }
              }
            },
            child: Text(ctx.tr('Delete'), style: TextStyle(fontWeight: FontWeight.bold)),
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
            Text(
              context.tr('No Tournaments Found'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('Create a tournament event to start managing teams, fixtures, and live scores.'),
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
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
        // Title Header (Removed + Create Event button as requested)
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.hub_rounded,
                size: 18,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: 8),
            Text(context.tr('Tournament Management Hub'), style: AppTypography.h3),
          ],
        ),
        const SizedBox(height: 14),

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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 450;
                    return isCompact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withAlpha(20),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.emoji_events_rounded, color: AppColors.primary, size: 20),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(context.tr('Selected Event:'), style: TextStyle(fontSize: 11, color: Colors.grey)),
                                        DropdownButton<String>(
                                          value: _selectedTournamentId,
                                          isDense: true,
                                          isExpanded: true,
                                          underline: const SizedBox(),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                          items: widget.events.map((e) {
                                            return DropdownMenuItem<String>(
                                              value: e.id,
                                              child: Text(e.title, overflow: TextOverflow.ellipsis),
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
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${selectedEvt.sport} • ${selectedEvt.format}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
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
                                      items: [
                                        DropdownMenuItem(value: 'UPCOMING', child: Text(context.tr('UPCOMING'))),
                                        DropdownMenuItem(value: 'REGISTRATION_OPEN', child: Text(context.tr('REGISTRATION OPEN'))),
                                        DropdownMenuItem(value: 'REGISTRATION_CLOSED', child: Text(context.tr('REGISTRATION CLOSED'))),
                                        DropdownMenuItem(value: 'ONGOING', child: Text(context.tr('LIVE / ONGOING'))),
                                        DropdownMenuItem(value: 'COMPLETED', child: Text(context.tr('COMPLETED'))),
                                        DropdownMenuItem(value: 'CANCELLED', child: Text(context.tr('CANCELLED'))),
                                        DropdownMenuItem(value: 'DRAFT', child: Text(context.tr('DRAFT'))),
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
                          )
                        : Row(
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
                                        Text(context.tr('Event: '), style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                                  Text(context.tr('Live Status'), style: TextStyle(fontSize: 10, color: Colors.grey)),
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
                                      items: [
                                        DropdownMenuItem(value: 'UPCOMING', child: Text(context.tr('UPCOMING'))),
                                        DropdownMenuItem(value: 'REGISTRATION_OPEN', child: Text(context.tr('REGISTRATION OPEN'))),
                                        DropdownMenuItem(value: 'REGISTRATION_CLOSED', child: Text(context.tr('REGISTRATION CLOSED'))),
                                        DropdownMenuItem(value: 'ONGOING', child: Text(context.tr('LIVE / ONGOING'))),
                                        DropdownMenuItem(value: 'COMPLETED', child: Text(context.tr('COMPLETED'))),
                                        DropdownMenuItem(value: 'CANCELLED', child: Text(context.tr('CANCELLED'))),
                                        DropdownMenuItem(value: 'DRAFT', child: Text(context.tr('DRAFT'))),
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
                          );
                  },
                ),
              ),

              // Tab Bar (Scrollable to prevent text clipping)
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                tabs: [
                  Tab(text: context.tr('Teams ({regCount})', {'regCount': '$regCount'})),
                  Tab(text: context.tr('Fixtures ({fixtureCount})', {'fixtureCount': '$fixtureCount'})),
                  Tab(text: context.tr('Points Table')),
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
    if (s.contains('UPCOMING')) return 'UPCOMING';
    if (s.contains('CLOSED')) return 'REGISTRATION_CLOSED';
    if (s.contains('OPEN')) return 'REGISTRATION_OPEN';
    if (s.contains('ONGOING') || s.contains('LIVE')) return 'ONGOING';
    if (s.contains('COMPLETED') || s.contains('FINISHED')) return 'COMPLETED';
    if (s.contains('CANCEL')) return 'CANCELLED';
    if (s.contains('DRAFT')) return 'DRAFT';
    return 'REGISTRATION_OPEN';
  }

  Widget _buildRegistrationsTab(String tournamentId, bool isDark) {
    final regsAsync = ref.watch(tournamentRegistrationsProvider(tournamentId));
    final approvedTeamsAsync = ref.watch(approvedTeamsProvider(tournamentId));

    return regsAsync.when(
      data: (regs) {
        final approvedList = approvedTeamsAsync.asData?.value ?? [];

        final List<Widget> cards = [];
        final Set<String> addedNames = {};

        for (final reg in regs) {
          final regId = (reg['id'] ?? '').toString();
          final team = reg['team'] is Map ? reg['team'] as Map : {};
          final name = (team['name'] ?? reg['teamName'] ?? '').toString();
          if (name.isEmpty || name.toLowerCase() == 'team' || name.toLowerCase() == 'registered team') continue;

          final status = (reg['status'] ?? 'PENDING').toString().toUpperCase();

          List<Map<String, dynamic>> roster = [];
          if (reg['rosterDetails'] is List) {
            roster = (reg['rosterDetails'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
          }

          String captName = (reg['captainName'] ?? team['captainName'] ?? '').toString();
          String captMobile = (reg['captainMobile'] ?? team['captainMobile'] ?? '').toString();

          if (roster.isNotEmpty) {
            final firstPlayer = roster.first;
            if (captName.isEmpty || captName == 'Team Captain') {
              captName = (firstPlayer['name'] ?? firstPlayer['playerName'] ?? 'Team Captain').toString();
            }
            if (captMobile.isEmpty || captMobile == 'N/A') {
              captMobile = (firstPlayer['phone'] ?? firstPlayer['contactNo'] ?? firstPlayer['mobile'] ?? 'N/A').toString();
            }
          }

          if (captName.isEmpty) captName = 'Team Captain';
          if (captMobile.isEmpty) captMobile = 'N/A';

          addedNames.add(name.toLowerCase());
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

        // Only add from approvedList if not already in regs and not generic dummy 'Team'
        for (final appTeam in approvedList) {
          final name = (appTeam['name'] ?? '').toString();
          if (name.isEmpty || name.toLowerCase() == 'team' || name.toLowerCase() == 'registered team' || addedNames.contains(name.toLowerCase())) {
            continue;
          }
          cards.add(_buildTeamManagementCard(
            regId: '',
            name: name,
            status: 'APPROVED',
            captainName: (appTeam['captainName'] ?? 'Team Captain').toString(),
            captainMobile: (appTeam['captainMobile'] ?? 'N/A').toString(),
            roster: const [],
            isDark: isDark,
          ));
        }

        if (cards.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(context.tr('No Registered Teams'), style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(context.tr('Teams that register will appear here for management and approvals.'), style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: cards,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(context.tr('Failed to load registrations: {err}', {'err': '$err'}), style: const TextStyle(color: Colors.red))),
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
      margin: const EdgeInsets.only(bottom: 12),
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 18),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isApproved
                            ? AppColors.primaryGreen
                            : isRejected
                                ? Colors.red
                                : Colors.amber[700],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Captain: $captainName  •  📞 $captainMobile  •  Roster: ${roster.isEmpty ? "4" : roster.length} Players',
                  style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                        size: 16,
                      ),
                      label: Text(
                        isExpanded ? context.tr('Hide Roster') : context.tr('View Roster'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    if (!isApproved && regId.isNotEmpty)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _updateRegStatus(regId, 'APPROVED'),
                        icon: const Icon(Icons.check_circle_outline, size: 14),
                        label: Text(context.tr('Approve'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    if (regId.isNotEmpty)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _updateRegStatus(regId, 'REJECTED'),
                        icon: const Icon(Icons.cancel_outlined, size: 14),
                        label: Text(context.tr('Reject'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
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
                  ? Text(
                      context.tr('Official registered squad roster active.'),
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
              Text(
                context.tr('Match Fixtures'),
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
                    label: Text(context.tr('Auto-Draw'), style: TextStyle(fontSize: 10)),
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
                    label: Text(context.tr('+ Custom'), style: TextStyle(fontSize: 10)),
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
                        Text(context.tr('No Matches Scheduled Yet'), style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(context.tr('Tap "Auto-Draw" or "+ Custom" above to add matches for this tournament.'), style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: matches.length,
                itemBuilder: (ctx, index) {
                  final m = matches[index];
                  final isLive = m.status == MatchStatus.live;
                  final isCompleted = m.status == MatchStatus.completed;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isLive
                            ? Colors.red.withAlpha(128)
                            : (isDark ? Colors.white.withAlpha(20) : const Color(0xFFE2E8F0)),
                        width: isLive ? 1.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row: Match badge, status, and actions (edit, delete)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(25),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    ctx.tr('MATCH {index}', {'index': '${index + 1}'}),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isLive
                                        ? Colors.red.withAlpha(30)
                                        : (isCompleted ? Colors.green.withAlpha(30) : Colors.grey.withAlpha(30)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isLive
                                        ? ctx.tr('🔴 LIVE')
                                        : (isCompleted ? 'COMPLETED' : 'SCHEDULED'),
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: isLive
                                          ? Colors.red
                                          : (isCompleted ? Colors.green : Colors.grey[700]),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_calendar_rounded, color: AppColors.primary, size: 18),
                                  onPressed: () => _showEditFixtureDialog(m),
                                  tooltip: ctx.tr('Edit Fixture'),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                ),
                                const SizedBox(width: 2),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                  onPressed: () => _confirmDeleteFixture(m),
                                  tooltip: ctx.tr('Delete Fixture'),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Middle Versus Section: Team A <---> VS <---> Team B
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withAlpha(8) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              // Team A
                              Expanded(
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: Colors.blue.withAlpha(35),
                                      child: Text(
                                        m.teamAName.isNotEmpty ? m.teamAName[0].toUpperCase() : 'A',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        m.teamAName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // VS Badge
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withAlpha(45),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    ctx.tr('VS'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ),
                              ),
                              // Team B
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.teamBName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                                        textAlign: TextAlign.end,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: Colors.deepOrange.withAlpha(35),
                                      child: Text(
                                        m.teamBName.isNotEmpty ? m.teamBName[0].toUpperCase() : 'B',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Footer Row: Match Time / Venue info & Live Score button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '${m.scheduledDate} • ${m.startTime}',
                                          style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w500),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (m.venueName.isNotEmpty && m.venueName != 'null') ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            m.venueName,
                                            style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isLive ? Colors.red : AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => context.push(AppRoutes.liveScoring.replaceAll(':id', m.id)),
                              icon: Icon(
                                isLive ? Icons.sensors_rounded : Icons.sports_score_rounded,
                                size: 13,
                              ),
                              label: Text(
                                isLive ? ctx.tr('Live Score') : ctx.tr('Score Match'),
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(context.tr('Failed to load fixtures: {err}', {'err': '$err'}), style: const TextStyle(color: Colors.red))),
          ),
        ),
      ],
    );
  }

  void _showEditPointsDialog(String tournamentId, {TournamentStanding? targetStanding, String? preselectedTeamId}) {
    final approvedList = ref.read(approvedTeamsProvider(tournamentId)).asData?.value ?? [];
    final currentStandings = ref.read(tournamentStandingsProvider(tournamentId)).asData?.value ?? [];

    String selectedTeamId = targetStanding?.teamId ?? preselectedTeamId ?? '';
    if (selectedTeamId.isEmpty && approvedList.isNotEmpty) {
      selectedTeamId = approvedList.first['id'].toString();
    } else if (selectedTeamId.isEmpty && currentStandings.isNotEmpty) {
      selectedTeamId = currentStandings.first.teamId;
    }

    TournamentStanding? teamStanding = targetStanding ??
        (currentStandings.any((s) => s.teamId == selectedTeamId)
            ? currentStandings.firstWhere((s) => s.teamId == selectedTeamId)
            : null);

    final playedCtrl = TextEditingController(text: (teamStanding?.played ?? 0).toString());
    final wonCtrl = TextEditingController(text: (teamStanding?.won ?? 0).toString());
    final lostCtrl = TextEditingController(text: (teamStanding?.lost ?? 0).toString());
    final drawnCtrl = TextEditingController(text: (teamStanding?.drawn ?? 0).toString());
    final pointsCtrl = TextEditingController(text: (teamStanding?.points ?? 0).toString());
    final reasonCtrl = TextEditingController(text: 'Organizer points adjustment');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sbContext, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(Icons.edit_note_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Text(ctx.tr('Edit Points Table'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ctx.tr('Select Team:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButton<String>(
                      value: selectedTeamId.isNotEmpty ? selectedTeamId : null,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: approvedList.isNotEmpty
                          ? approvedList.map((t) {
                              final name = (t['name'] ?? (t['team'] is Map ? (t['team'] as Map)['name'] : null) ?? t['teamName'] ?? '').toString();
                              final displayName = (name.isEmpty || name == 'null') ? 'Team ${t['id']}' : name;
                              return DropdownMenuItem(value: t['id'].toString(), child: Text(displayName, style: const TextStyle(fontSize: 13)));
                            }).toList()
                          : currentStandings.map((s) => DropdownMenuItem(value: s.teamId, child: Text(s.teamName, style: const TextStyle(fontSize: 13)))).toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setDialogState(() {
                          selectedTeamId = val;
                          teamStanding = currentStandings.any((s) => s.teamId == selectedTeamId)
                              ? currentStandings.firstWhere((s) => s.teamId == selectedTeamId)
                              : null;
                          playedCtrl.text = (teamStanding?.played ?? 0).toString();
                          wonCtrl.text = (teamStanding?.won ?? 0).toString();
                          lostCtrl.text = (teamStanding?.lost ?? 0).toString();
                          drawnCtrl.text = (teamStanding?.drawn ?? 0).toString();
                          pointsCtrl.text = (teamStanding?.points ?? 0).toString();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(ctx.tr('Team Match & Points Statistics:'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: playedCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: ctx.tr('Played (P)'), isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: wonCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: ctx.tr('Won (W)'), isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: lostCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: ctx.tr('Lost (L)'), isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: drawnCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: ctx.tr('Drawn (D)'), isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: pointsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: ctx.tr('Points (PTS)'), isDense: true, border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reasonCtrl,
                    decoration: InputDecoration(labelText: ctx.tr('Reason / Note'), isDense: true, border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('Cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (selectedTeamId.isEmpty) return;
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(ctx);
                  try {
                    final newPlayed = int.tryParse(playedCtrl.text.trim()) ?? (teamStanding?.played ?? 0);
                    final newWon = int.tryParse(wonCtrl.text.trim()) ?? (teamStanding?.won ?? 0);
                    final newLost = int.tryParse(lostCtrl.text.trim()) ?? (teamStanding?.lost ?? 0);
                    final newDrawn = int.tryParse(drawnCtrl.text.trim()) ?? (teamStanding?.drawn ?? 0);
                    final newPoints = int.tryParse(pointsCtrl.text.trim()) ?? (teamStanding?.points ?? 0);

                    final currentP = teamStanding?.played ?? 0;
                    final currentW = teamStanding?.won ?? 0;
                    final currentL = teamStanding?.lost ?? 0;
                    final currentD = teamStanding?.drawn ?? 0;
                    final currentPts = teamStanding?.points ?? 0;

                    final playedAdj = newPlayed - currentP;
                    final wonAdj = newWon - currentW;
                    final lostAdj = newLost - currentL;
                    final drawnAdj = newDrawn - currentD;
                    final pointsAdj = newPoints - currentPts;

                    final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                    await remoteDs.createStandingAdjustment(
                      tournamentId: tournamentId,
                      teamId: selectedTeamId,
                      pointsAdjustment: pointsAdj,
                      playedAdjustment: playedAdj,
                      wonAdjustment: wonAdj,
                      lostAdjustment: lostAdj,
                      drawnAdjustment: drawnAdj,
                      reason: reasonCtrl.text.trim(),
                    );

                    if (mounted) {
                      ref.invalidate(tournamentStandingsProvider(tournamentId));
                      ref.invalidate(pointsTableProvider(tournamentId));
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Points table updated successfully!')),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(ctx.tr('Failed to update points table: {e}', {'e': '$e'})), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                child: Text(ctx.tr('Save Standings'), style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStandingsTab(String tournamentId, bool isDark) {
    final standingsAsync = ref.watch(tournamentStandingsProvider(tournamentId));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Tournament Standings'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ElevatedButton.icon(
                icon: const Icon(Icons.edit_note_rounded, size: 16),
                label: Text(context.tr('Edit Points Table'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => _showEditPointsDialog(tournamentId),
              ),
            ],
          ),
        ),
        Expanded(
          child: standingsAsync.when(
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
                        Text(context.tr('No Standings Data Yet'), style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(context.tr('Points table and standings will generate automatically as matches finish, or you can edit/initialize them manually.'), style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showEditPointsDialog(tournamentId),
                          icon: const Icon(Icons.add_chart_rounded, size: 16),
                          label: Text(context.tr('Initialize Points Table')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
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
                    0: FixedColumnWidth(28),
                    1: FlexColumnWidth(2),
                    2: FixedColumnWidth(26),
                    3: FixedColumnWidth(26),
                    4: FixedColumnWidth(26),
                    5: FixedColumnWidth(32),
                    6: FixedColumnWidth(34),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(isDark ? 30 : 15),
                      ),
                      children: [
                        Padding(padding: EdgeInsets.all(6), child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text(context.tr('Team'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text('P', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text('W', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text('L', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text(context.tr('PTS'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.all(6), child: Text(context.tr('Edit'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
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
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: context.tr('Edit {teamName} Points', {'teamName': '${s.teamName}'}),
                              onPressed: () => _showEditPointsDialog(tournamentId, targetStanding: s),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(context.tr('Failed to load standings: {err}', {'err': '$err'}), style: const TextStyle(color: Colors.red))),
          ),
        ),
      ],
    );
  }
}
