import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'organizer_auth_providers.dart';

final organizerDashboardDataProvider =
    FutureProvider.autoDispose<OrganizerDashboardData>((ref) async {
  final authState = ref.watch(organizerAuthStateProvider);
  final organizerId = authState.organizer?.id ?? 'org_001';

  // Simulate API network latency for data fetch
  await Future.delayed(const Duration(milliseconds: 500));

  return const OrganizerDashboardData(
    totalEvents: 0,
    activeEvents: 0,
    upcomingMatchesCount: 0,
    registeredTeamsCount: 0,
    registeredPlayersCount: 0,
    completedMatchesCount: 0,
    pendingApprovalsCount: 0,
    upcomingEvents: [],
    upcomingMatches: [],
    pendingActions: [],
    recentActivities: [],
    notifications: [],
  );
});
