import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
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

class StatDetailModal extends StatelessWidget {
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
            child: _buildBodyContent(context, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, bool isDark) {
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
        final teams = [
          (name: 'Jaipur Strikers XI', captain: 'Suresh Kumar', sport: 'Cricket', players: 15, status: 'Verified'),
          (name: 'Pink City Warriors', captain: 'Amit Sharma', sport: 'Cricket', players: 18, status: 'Verified'),
          (name: 'Desert Panthers FC', captain: 'Rahul Verma', sport: 'Football', players: 16, status: 'Verified'),
          (name: 'Royal Jaipur Kings', captain: 'Vikram Singh', sport: 'Cricket', players: 15, status: 'Pending'),
          (name: 'Rambagh Titans', captain: 'Rohit Meena', sport: 'Basketball', players: 12, status: 'Verified'),
        ];

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: teams.length,
          itemBuilder: (ctx, idx) {
            final t = teams[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.groups_rounded, color: Colors.purple),
                title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Captain: ${t.captain} • ${t.sport} (${t.players} Players)'),
                trailing: Chip(
                  label: Text(t.status, style: TextStyle(color: t.status == 'Verified' ? AppColors.primaryGreen : Colors.amber[900], fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: (t.status == 'Verified' ? AppColors.primaryGreen : Colors.amber).withAlpha(30),
                ),
              ),
            );
          },
        );

      case StatType.registeredPlayers:
        final players = [
          (name: 'Suresh Kumar', role: 'Captain & All-Rounder', team: 'Jaipur Strikers XI', age: 24, phone: '9876543210'),
          (name: 'Amit Sharma', role: 'Opening Batsman', team: 'Pink City Warriors', age: 22, phone: '9876543211'),
          (name: 'Rahul Verma', role: 'Striker / Forward', team: 'Desert Panthers FC', age: 25, phone: '9876543212'),
          (name: 'Vikram Singh', role: 'Fast Bowler', team: 'Royal Jaipur Kings', age: 23, phone: '9876543213'),
          (name: 'Rohit Meena', role: 'Point Guard', team: 'Rambagh Titans', age: 21, phone: '9876543214'),
        ];

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: players.length,
          itemBuilder: (ctx, idx) {
            final p = players[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.person_pin_outlined, color: Colors.teal),
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${p.role} • ${p.team}\nAge: ${p.age} • Mobile: ${p.phone}'),
                isThreeLine: true,
              ),
            );
          },
        );

      case StatType.completedMatches:
        final matches = [
          (match: 'Jaipur Strikers XI (168/4) vs Pink City Warriors (145/8)', winner: 'Jaipur Strikers XI won by 23 runs', date: 'Yesterday'),
          (match: 'Desert Panthers FC (3) vs Rambagh Titans (1)', winner: 'Desert Panthers FC won by 3-1', date: '28 Aug'),
          (match: 'Malviya Lions (112/10) vs Royal Jaipur Kings (114/2)', winner: 'Royal Kings won by 8 wickets', date: '27 Aug'),
        ];

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: matches.length,
          itemBuilder: (ctx, idx) {
            final m = matches[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.check_circle_rounded, color: Colors.blue),
                title: Text(m.match, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('Result: ${m.winner} • ${m.date}'),
              ),
            );
          },
        );

      case StatType.pendingApprovals:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildApprovalCard(context, 'Royal Jaipur Kings', 'Team Registration Entry for Cricket T20', 'Submitted 2 hours ago'),
            _buildApprovalCard(context, 'Karan Malhotra (Player)', 'Individual Entry for Futsal 5v5', 'Submitted 5 hours ago'),
            _buildApprovalCard(context, 'Pink City Spikers', 'Team Registration Entry for Volleyball', 'Submitted 1 day ago'),
          ],
        );
    }
  }

  Widget _buildApprovalCard(BuildContext context, String title, String subtitle, String time) {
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
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Rejected "$title" entry')),
                    );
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
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Approved "$title" entry!'), backgroundColor: AppColors.primaryGreen),
                    );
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
