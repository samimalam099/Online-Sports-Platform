import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'event_details_modal.dart';
import 'live_points_table_modal.dart';

enum StatType {
  totalEvents,
  activeEvents,
  upcomingMatches,
  registeredTeams,
  registeredPlayers,
  completedMatches,
  pendingApprovals,
}

class StatDetailModal extends ConsumerWidget {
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

  String get _title {
    switch (type) {
      case StatType.totalEvents:
        return 'Total Events Breakdown (${data.totalEvents})';
      case StatType.activeEvents:
        return 'Currently Active Events (${data.activeEvents})';
      case StatType.upcomingMatches:
        return 'Upcoming Scheduled Matches (${data.upcomingMatchesCount})';
      case StatType.registeredTeams:
        return 'Registered Teams Roster (${data.registeredTeamsCount})';
      case StatType.registeredPlayers:
        return 'Registered Active Players (${data.registeredPlayersCount})';
      case StatType.completedMatches:
        return 'Completed Matches & Results (${data.completedMatchesCount})';
      case StatType.pendingApprovals:
        return 'Pending Verification Requests (${data.pendingApprovalsCount})';
    }
  }

  IconData get _icon {
    switch (type) {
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
    }
  }

  Color get _color {
    switch (type) {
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
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Body List View
          Expanded(
            child: _buildBodyContent(context, ref, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, WidgetRef ref, bool isDark) {
    switch (type) {
      case StatType.totalEvents:
      case StatType.activeEvents:
        final eventsList = type == StatType.activeEvents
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
                subtitle: Text('${evt.sport} • ${evt.format} • ${evt.teamsCount} Teams'),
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
                  child: const Text('Open Event', style: TextStyle(fontSize: 11, color: Colors.white)),
                ),
              ),
            );
          },
        );

      case StatType.upcomingMatches:
        if (data.upcomingMatches.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No Upcoming Matches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('Scheduled match fixtures will appear here.', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                title: Text('${m.teamA} vs ${m.teamB}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${m.sport} • ${m.date} at ${m.time} • ${m.venue}'),
                trailing: Chip(
                  label: Text('Scheduled', style: TextStyle(color: Colors.orange[800], fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.orange.withAlpha(30),
                ),
              ),
            );
          },
        );

      case StatType.registeredTeams:
        final actions = data.pendingActions;
        if (actions.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No Registered Teams Yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('Registered teams and approved rosters will appear here.', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
            final isApproved = act.isApproved;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.groups_rounded, color: Colors.purple),
                title: Text(act.teamName ?? act.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Event: ${act.tournamentName ?? "Tournament"} • Captain: ${act.captainName ?? "Captain"}'),
                trailing: Chip(
                  label: Text(isApproved ? 'Approved' : 'Pending',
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
              });
            }
          }
        }

        if (allPlayers.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_outline_rounded, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No Active Registered Players', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('Active player roster details submitted by teams will appear here.', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                leading: const Icon(Icons.person_pin_outlined, color: Colors.teal),
                title: Text(p['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Role: ${p['role']} • Team: ${p['team']}\nContact: ${p['contact']} ${p['code'].isNotEmpty ? "• Code: ${p['code']}" : ""}'),
                isThreeLine: true,
              ),
            );
          },
        );

      case StatType.completedMatches:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text('No Completed Matches Yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 4),
                Text('Completed match results and scores will appear here.', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        );

      case StatType.pendingApprovals:
        final pendingActions = data.pendingActions.where((a) => !a.isApproved).toList();
        if (pendingActions.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pending_actions_rounded, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No Pending Approvals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('Pending team verification requests will appear here.', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
            return _buildApprovalCard(context, ref, act);
          },
        );
    }
  }

  Widget _buildApprovalCard(BuildContext context, WidgetRef ref, PendingActionItem act) {
    final title = act.teamName ?? act.title;
    final subtitle = act.subtitle;
    final time = 'Pending';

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
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () async {
                    try {
                      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                      await remoteDs.updateRegistrationStatus(
                        tournamentId: act.tournamentId ?? '',
                        registrationId: act.id,
                        status: 'REJECTED',
                      );
                      ref.invalidate(organizerDashboardDataProvider);
                      if (act.tournamentId != null && act.tournamentId!.isNotEmpty) {
                        ref.invalidate(approvedTeamsProvider(act.tournamentId!));
                      }
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Rejected "$title" entry')),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to reject: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('Reject', style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () async {
                    try {
                      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                      await remoteDs.updateRegistrationStatus(
                        tournamentId: act.tournamentId ?? '',
                        registrationId: act.id,
                        status: 'APPROVED',
                      );
                      ref.invalidate(organizerDashboardDataProvider);
                      if (act.tournamentId != null && act.tournamentId!.isNotEmpty) {
                        ref.invalidate(approvedTeamsProvider(act.tournamentId!));
                      }
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Approved "$title" entry!'), backgroundColor: AppColors.primaryGreen),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to approve: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('Approve Entry', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
