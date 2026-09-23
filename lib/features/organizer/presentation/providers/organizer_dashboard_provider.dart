import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';

final organizerDashboardDataProvider =
    FutureProvider.autoDispose<OrganizerDashboardData>((ref) async {
  final repo = ref.watch(tournamentRepositoryProvider);
  final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);

  List<OrganizerEventItem> events = [];
  int registeredTeamsSum = 0;
  int activeEventsCount = 0;

  try {
    final tournaments = await repo.getTournaments();
    events = tournaments.map((t) {
      registeredTeamsSum += t.currentRegisteredTeams;
      final st = t.status.name.toUpperCase();
      if (st == 'UPCOMING' || st == 'ONGOING' || st == 'ACTIVE' || st == 'REGISTRATIONOPEN') {
        activeEventsCount++;
      }

      return OrganizerEventItem(
        id: t.id,
        title: t.name,
        sport: t.sportName,
        format: t.format.name.toUpperCase(),
        date: '${t.startDate.split("T").first} - ${t.endDate.split("T").first}',
        venue: (t.venueName.isNotEmpty ? t.venueName : t.location),
        teamsCount: t.currentRegisteredTeams,
        status: t.status.name.replaceAll(RegExp(r'([A-Z])'), ' \$1').trim().toUpperCase(),
      );
    }).toList();
  } catch (_) {
    events = [];
  }

  // Fetch real team registrations for organizer from backend API
  List<PendingActionItem> pendingActionsList = [];
  try {
    final pendingRegs = await remoteDs.getOrganizerPendingRegistrations();
    for (final reg in pendingRegs) {
      final team = reg['team'] is Map ? reg['team'] as Map : {};
      final tourn = reg['tournament'] is Map ? reg['tournament'] as Map : {};
      final teamName = (team['name'] ?? reg['teamName'] ?? 'Registered Team').toString();
      final tournTitle = (tourn['name'] ?? 'Tournament').toString();
      final status = (reg['status'] ?? 'PENDING').toString();
      final regId = (reg['id'] ?? '').toString();
      final tId = (reg['tournamentId'] ?? '').toString();
      final captName = reg['captainName']?.toString() ?? team['captainName']?.toString() ?? 'Captain';
      final captMobile = reg['captainMobile']?.toString() ?? team['captainMobile']?.toString() ?? team['mobileNumber']?.toString();
      
      List<Map<String, dynamic>> rosterList = [];
      if (reg['rosterDetails'] is List) {
        rosterList = (reg['rosterDetails'] as List)
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      } else if (team['rosterDetails'] is List) {
        rosterList = (team['rosterDetails'] as List)
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }

      pendingActionsList.add(
        PendingActionItem(
          id: regId,
          tournamentId: tId,
          title: 'Team Registration: $teamName',
          subtitle: 'Event: $tournTitle • Status: $status',
          category: 'Team Registration',
          actionLabel: status == 'APPROVED' ? 'Approved ✓' : 'Approve Team',
          isApproved: status == 'APPROVED',
          teamName: teamName,
          tournamentName: tournTitle,
          captainName: captName,
          captainMobile: captMobile,
          rosterPlayers: rosterList,
        ),
      );
    }
  } catch (_) {}

  int totalRosterPlayers = 0;
  for (final act in pendingActionsList) {
    if (act.rosterPlayers != null && act.rosterPlayers!.isNotEmpty) {
      totalRosterPlayers += act.rosterPlayers!.length;
    }
  }

  final totalEvts = events.length;
  final pendingCount = pendingActionsList.where((a) => !a.isApproved).length;

  return OrganizerDashboardData(
    totalEvents: totalEvts,
    activeEvents: activeEventsCount,
    upcomingMatchesCount: 0,
    registeredTeamsCount: pendingActionsList.length > 0 ? pendingActionsList.length : registeredTeamsSum,
    registeredPlayersCount: totalRosterPlayers,
    completedMatchesCount: 0,
    pendingApprovalsCount: pendingCount,
    upcomingEvents: events,
    upcomingMatches: const [],
    pendingActions: pendingActionsList,
    recentActivities: const [],
    notifications: const [],
  );
});
