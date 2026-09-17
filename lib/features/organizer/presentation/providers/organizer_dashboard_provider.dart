import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'organizer_auth_providers.dart';

import '../../../tournaments/presentation/providers/tournament_providers.dart';

final organizerDashboardDataProvider =
    FutureProvider.autoDispose<OrganizerDashboardData>((ref) async {
  final repo = ref.watch(tournamentRepositoryProvider);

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

  final totalEvts = events.length;
  final registeredPlayersEst = registeredTeamsSum * 11; // 11 players per team average

  return OrganizerDashboardData(
    totalEvents: totalEvts,
    activeEvents: activeEventsCount > 0 ? activeEventsCount : totalEvts,
    upcomingMatchesCount: totalEvts * 4,
    registeredTeamsCount: registeredTeamsSum,
    registeredPlayersCount: registeredPlayersEst,
    completedMatchesCount: totalEvts * 2,
    pendingApprovalsCount: 0,
    upcomingEvents: events,
    upcomingMatches: const [],
    pendingActions: const [],
    recentActivities: const [],
    notifications: const [],
  );
});
