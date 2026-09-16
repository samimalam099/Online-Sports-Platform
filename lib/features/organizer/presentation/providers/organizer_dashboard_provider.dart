import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'organizer_auth_providers.dart';

import '../../../tournaments/presentation/providers/tournament_providers.dart';

final organizerDashboardDataProvider =
    FutureProvider.autoDispose<OrganizerDashboardData>((ref) async {
  final authState = ref.watch(organizerAuthStateProvider);
  final repo = ref.watch(tournamentRepositoryProvider);

  List<OrganizerEventItem> events = [];
  try {
    final tournaments = await repo.getTournaments();
    events = tournaments.map((t) {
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

  return OrganizerDashboardData(
    totalEvents: events.length,
    activeEvents: events.length,
    upcomingMatchesCount: 0,
    registeredTeamsCount: 0,
    registeredPlayersCount: 0,
    completedMatchesCount: 0,
    pendingApprovalsCount: 0,
    upcomingEvents: events,
    upcomingMatches: const [],
    pendingActions: const [],
    recentActivities: const [],
    notifications: const [],
  );
});
