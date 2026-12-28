import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/player_avatar.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'event_details_modal.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/excel_export_service.dart';
enum StatType {
  totalEvents,
  activeEvents,
  upcomingMatches,
  registeredTeams,
  registeredPlayers,
  completedMatches,
  pendingApprovals,
  totalMatches,
}

class StatDetailModal extends ConsumerStatefulWidget {
  final StatType type;
  final OrganizerDashboardData data;

  const StatDetailModal({
    super.key,
    required this.type,
    required this.data,
  });

  static Future<void> show(
    BuildContext context, {
    required StatType type,
    required OrganizerDashboardData data,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatDetailModal(type: type, data: data),
    );
  }

  @override
  ConsumerState<StatDetailModal> createState() => _StatDetailModalState();
}

class _StatDetailModalState extends ConsumerState<StatDetailModal> {
  final Set<String> _processingKeys = {};
  final Map<String, String> _resolvedStatuses = {};
  String? _downloadStatus;
  bool _isDownloadError = false;

  OrganizerDashboardData get data =>
      ref.watch(organizerDashboardDataProvider).valueOrNull ?? widget.data;

  String get _title {
    final d = data;
    switch (widget.type) {
      case StatType.totalEvents:
        return 'Total Events Breakdown (${d.totalEvents})';
      case StatType.activeEvents:
        return 'Currently Active Events (${d.activeEvents})';
      case StatType.upcomingMatches:
        return 'Upcoming Scheduled Matches (${d.upcomingMatchesCount})';
      case StatType.registeredTeams:
        return 'Registered Teams Roster (${d.registeredTeamsCount})';
      case StatType.registeredPlayers:
        return 'Registered Active Players (${d.registeredPlayersCount})';
      case StatType.completedMatches:
        return 'Completed Matches & Results (${d.completedMatchesCount})';
      case StatType.pendingApprovals:
        final remaining = d.pendingActions.where((a) {
          final res = _resolvedStatuses[a.id];
          if (res != null) return false;
          return !a.isApproved;
        }).length;
        return 'Pending Verification Requests ($remaining)';
      case StatType.totalMatches:
        return 'All Matches & Fixtures (${d.upcomingMatchesCount + d.completedMatchesCount})';
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case StatType.totalEvents:
        return Icons.emoji_events_rounded;
      case StatType.activeEvents:
        return Icons.bolt_rounded;
      case StatType.upcomingMatches:
        return Icons.calendar_month_rounded;
      case StatType.registeredTeams:
        return Icons.groups_rounded;
      case StatType.registeredPlayers:
        return Icons.person_rounded;
      case StatType.completedMatches:
        return Icons.check_circle_rounded;
      case StatType.pendingApprovals:
        return Icons.pending_actions_rounded;
      case StatType.totalMatches:
        return Icons.sports_score_rounded;
    }
  }

  Color get _color {
    switch (widget.type) {
      case StatType.totalEvents:
        return const Color(0xFF0E395B);
      case StatType.activeEvents:
        return AppColors.primaryGreen;
      case StatType.upcomingMatches:
        return Colors.orange;
      case StatType.registeredTeams:
        return Colors.purple;
      case StatType.registeredPlayers:
        return Colors.teal;
      case StatType.completedMatches:
        return Colors.blue;
      case StatType.pendingApprovals:
        return Colors.deepOrange;
      case StatType.totalMatches:
        return const Color(0xFF6366F1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _color.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: _color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    context.tr('Download'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () => _downloadCurrentList(context),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (_downloadStatus != null)
            Container(
              width: double.infinity,
              color: (_isDownloadError ? Colors.red : AppColors.primaryGreen)
                  .withAlpha(25),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _downloadStatus!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _isDownloadError
                      ? Colors.red.shade700
                      : AppColors.primaryGreen,
                ),
              ),
            ),

          // Body List View
          Expanded(
            child: _buildBodyContent(context, isDark),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadCurrentList(BuildContext context) async {
    final service = ref.read(excelExportServiceProvider);
    List<String> headers;
    List<List<Object?>> rows;
    String filename;

    switch (widget.type) {
      case StatType.totalEvents:
      case StatType.activeEvents:
        final list = widget.type == StatType.activeEvents
            ? data.upcomingEvents
                .where((e) => e.status.toLowerCase() != 'draft')
                .toList()
            : data.upcomingEvents;
        filename = widget.type == StatType.activeEvents
            ? 'active_events'
            : 'total_events';
        headers = const ['Tournament', 'Sport', 'Format', 'Date', 'Venue', 'Teams', 'Status'];
        rows = list
            .map((e) => [e.title, e.sport, e.format, e.date, e.venue, e.teamsCount, e.status])
            .toList();
        break;
      case StatType.registeredTeams:
      case StatType.pendingApprovals:
        final list = widget.type == StatType.pendingApprovals
            ? data.pendingActions
                .where((a) => _resolvedStatuses[a.id] == null && !a.isApproved)
                .toList()
            : data.pendingActions;
        filename = widget.type == StatType.pendingApprovals
            ? 'pending_approvals'
            : 'registered_teams';
        headers = const ['Tournament', 'Team Name', 'Captain', 'Mobile', 'Players'];
        rows = list
            .map((a) => [
                  a.tournamentName ?? '',
                  a.teamName ?? a.title,
                  a.captainName ?? '',
                  a.captainMobile ?? '',
                  a.rosterPlayers?.length ?? 0,
                ])
            .toList();
        break;
      case StatType.registeredPlayers:
        filename = 'registered_players';
        headers = const ['Team Name', 'Player Code', 'Player Name', 'Role', 'Mobile'];
        rows = [];
        for (final action in data.pendingActions) {
          final team = action.teamName ?? action.title;
          for (final p in action.rosterPlayers ?? const <Map<String, dynamic>>[]) {
            rows.add([
              team,
              p['playerCode'] ?? '',
              p['name'] ?? p['playerName'] ?? '',
              p['role'] ?? p['position'] ?? '',
              p['mobile'] ?? p['phone'] ?? '',
            ]);
          }
        }
        break;
      case StatType.upcomingMatches:
      case StatType.completedMatches:
      case StatType.totalMatches:
        final list = widget.type == StatType.completedMatches
            ? data.upcomingMatches
                .where((m) => m.status.toUpperCase() == 'COMPLETED')
                .toList()
            : data.upcomingMatches;
        filename = widget.type == StatType.completedMatches
            ? 'completed_matches'
            : 'matches_list';
        headers = const ['Sport', 'Team A', 'Team B', 'Date', 'Time', 'Venue', 'Status'];
        rows = list
            .map((m) => [m.sport, m.teamA, m.teamB, m.date, m.time, m.venue, m.status])
            .toList();
        break;
    }

    if (rows.isEmpty) {
      setState(() {
        _downloadStatus = 'No records to download';
        _isDownloadError = true;
      });
      return;
    }

    try {
      await service.exportRowsAsCsv(
        filename: filename,
        headers: headers,
        rows: rows,
      );
      if (!mounted) return;
      setState(() {
        _downloadStatus = 'Downloaded $filename.xlsx (${rows.length} rows)';
        _isDownloadError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloadStatus = 'Download failed: $e';
        _isDownloadError = true;
      });
    }
  }

  Widget _buildBodyContent(BuildContext context, bool isDark) {
    switch (widget.type) {
      case StatType.totalEvents:
      case StatType.activeEvents:
        final eventsList = widget.type == StatType.activeEvents
            ? data.upcomingEvents
                .where((e) => e.status.toLowerCase() != 'draft')
                .toList()
            : data.upcomingEvents;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: eventsList.length,
          itemBuilder: (ctx, idx) {
            final evt = eventsList[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.emoji_events_rounded, color: AppColors.primary),
                title: Text(evt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(ctx.tr('{sport} • {format} • {teamsCount} Teams', {'sport': '${evt.sport}', 'format': '${evt.format}', 'teamsCount': '${evt.teamsCount}'})),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    EventDetailsModal.show(context, evt);
                  },
                  child: Text(ctx.tr('Open Event'), style: TextStyle(fontSize: 11, color: Colors.white)),
                ),
              ),
            );
          },
        );

      case StatType.upcomingMatches:
        if (data.upcomingMatches.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(context.tr('No Upcoming Matches'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text(context.tr('Scheduled match fixtures will appear here.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.upcomingMatches.length,
          itemBuilder: (ctx, idx) {
            final m = data.upcomingMatches[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.sports_soccer_rounded, color: Colors.orange),
                title: Text(ctx.tr('{teamA} vs {teamB}', {'teamA': '${m.teamA}', 'teamB': '${m.teamB}'}), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(ctx.tr('{sport} • {date} at {time} • {venue}', {'sport': '${m.sport}', 'date': '${m.date}', 'time': '${m.time}', 'venue': '${m.venue}'})),
                trailing: Chip(
                  label: Text(ctx.tr('Scheduled'), style: TextStyle(color: Colors.orange[800], fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.orange.withAlpha(30),
                ),
              ),
            );
          },
        );

      case StatType.registeredTeams:
        final actions = data.pendingActions;
        if (actions.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(context.tr('No Registered Teams Yet'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text(context.tr('Registered teams and approved rosters will appear here.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: actions.length,
          itemBuilder: (ctx, idx) {
            final act = actions[idx];
            final isApproved = act.isApproved || _resolvedStatuses[act.id] == 'APPROVED';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: PlayerAvatar(
                  name: act.teamName ?? act.title,
                  imageUrl: act.teamLogo,
                  radius: 18,
                ),
                title: Text(act.teamName ?? act.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Event: ${act.tournamentName ?? "Tournament"} • Captain: ${act.captainName ?? "Captain"}'),
                trailing: Chip(
                  label: Text(isApproved ? ctx.tr('Approved') : ctx.tr('Pending'),
                      style: TextStyle(color: isApproved ? AppColors.primaryGreen : Colors.amber[900], fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: (isApproved ? AppColors.primaryGreen : Colors.amber).withAlpha(30),
                ),
              ),
            );
          },
        );

      case StatType.registeredPlayers:
        final List<Map<String, dynamic>> allPlayers = [];
        for (final act in data.pendingActions) {
          if (act.rosterPlayers != null && act.rosterPlayers!.isNotEmpty) {
            for (final p in act.rosterPlayers!) {
              allPlayers.add({
                'name': p['name'] ?? 'Player',
                'role': p['role'] ?? 'Player',
                'team': act.teamName ?? 'Registered Team',
                'contact': p['contactNo'] ?? act.captainMobile ?? 'N/A',
                'code': p['playerCode'] ?? '',
                'avatar': (p['profileImage'] ?? p['avatar'] ?? p['photoUrl'] ?? '').toString(),
              });
            }
          }
        }

        if (allPlayers.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_outline_rounded, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(context.tr('No Active Registered Players'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text(context.tr('Active player roster details submitted by teams will appear here.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: allPlayers.length,
          itemBuilder: (ctx, idx) {
            final p = allPlayers[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: PlayerAvatar(
                  name: p['name'].toString(),
                  imageUrl: p['avatar']?.toString(),
                  radius: 20,
                ),
                title: Text(p['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Role: ${p['role']} • Team: ${p['team']}\nContact: ${p['contact']} ${p['code'].isNotEmpty ? "• Code: ${p['code']}" : ""}'),
                isThreeLine: true,
              ),
            );
          },
        );

      case StatType.completedMatches:
        return Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text(context.tr('No Completed Matches Yet'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 4),
                Text(context.tr('Completed match results and scores will appear here.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        );

      case StatType.pendingApprovals:
        final pendingActions = data.pendingActions.where((a) {
          final res = _resolvedStatuses[a.id];
          if (res != null) return false;
          return !a.isApproved;
        }).toList();

        if (pendingActions.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded, size: 48, color: AppColors.primaryGreen),
                  SizedBox(height: 12),
                  Text(context.tr('All Verification Requests Handled'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text(context.tr('There are no pending team registration requests awaiting approval.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingActions.length,
          itemBuilder: (ctx, idx) {
            final act = pendingActions[idx];
            return _buildApprovalCard(context, act);
          },
        );

      case StatType.totalMatches:
        final matches = data.upcomingMatches;
        if (matches.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_score_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(context.tr('No Matches Scheduled'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text(context.tr('Generated fixtures and scheduled tournament matches will appear here.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: matches.length,
          itemBuilder: (ctx, idx) {
            final m = matches[idx];
            final isCompleted = m.status == 'COMPLETED' || m.status == 'FINISHED';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(
                  Icons.sports_score_rounded,
                  color: isCompleted ? Colors.blue : Colors.orange,
                ),
                title: Text(ctx.tr('{teamA} vs {teamB}', {'teamA': '${m.teamA}', 'teamB': '${m.teamB}'}), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(ctx.tr('{sport} • {date} at {time} • {venue}', {'sport': '${m.sport}', 'date': '${m.date}', 'time': '${m.time}', 'venue': '${m.venue}'})),
                trailing: Chip(
                  label: Text(
                    isCompleted ? ctx.tr('Completed') : ctx.tr('Scheduled'),
                    style: TextStyle(
                      color: isCompleted ? Colors.blue[800] : Colors.orange[800],
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: (isCompleted ? Colors.blue : Colors.orange).withAlpha(30),
                ),
              ),
            );
          },
        );
    }
  }

  Future<void> _handleAction(PendingActionItem act, String status) async {
    final key = '${act.id}_$status';
    setState(() => _processingKeys.add(key));

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);

      String tId = act.tournamentId ?? '';
      if (tId.isEmpty) {
        final currentData = data;
        if (currentData.upcomingEvents.isNotEmpty) {
          tId = currentData.upcomingEvents.first.id;
        }
      }

      await remoteDs.updateRegistrationStatus(
        tournamentId: tId,
        registrationId: act.id,
        status: status,
      );

      if (mounted) {
        setState(() {
          _resolvedStatuses[act.id] = status;
        });

        final actionWord = status == 'APPROVED' ? 'Approved' : 'Rejected';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('{actionWord} "{title}" successfully!', {'actionWord': '$actionWord', 'title': '${act.teamName ?? act.title}'})),
            backgroundColor: status == 'APPROVED' ? AppColors.primaryGreen : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      ref.invalidate(organizerDashboardDataProvider);
      if (tId.isNotEmpty) {
        ref.invalidate(approvedTeamsProvider(tId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to update: {e}', {'e': '$e'})),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _processingKeys.remove(key));
      }
    }
  }

  Widget _buildApprovalCard(BuildContext context, PendingActionItem act) {
    final title = act.teamName ?? act.title;
    final subtitle = act.subtitle;
    final isApproving = _processingKeys.contains('${act.id}_APPROVED');
    final isRejecting = _processingKeys.contains('${act.id}_REJECTED');
    final isBusy = isApproving || isRejecting;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    context.tr('Pending Verification'),
                    style: TextStyle(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            if (act.captainName != null && act.captainName!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Captain: ${act.captainName}${act.captainMobile != null ? " • ${act.captainMobile}" : ""}',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: isBusy ? null : () => _handleAction(act, 'REJECTED'),
                  child: isRejecting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
                        )
                      : Text(context.tr('Reject'), style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: isBusy ? null : () => _handleAction(act, 'APPROVED'),
                  child: isApproving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          context.tr('Approve Entry'),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
