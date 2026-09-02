import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'organizer_auth_providers.dart';

final organizerDashboardDataProvider =
    FutureProvider.autoDispose<OrganizerDashboardData>((ref) async {
  final authState = ref.watch(organizerAuthStateProvider);
  final organizerId = authState.organizer?.id ?? 'org_001';

  // Simulate API network latency for data fetch
  await Future.delayed(const Duration(milliseconds: 500));

  // Role-isolated mock data scoped to authenticated organizerId
  return OrganizerDashboardData(
    totalEvents: 14,
    activeEvents: 3,
    upcomingMatchesCount: 18,
    registeredTeamsCount: 64,
    registeredPlayersCount: 720,
    completedMatchesCount: 86,
    pendingApprovalsCount: 5,
    upcomingEvents: [
      const OrganizerEventItem(
        id: 'evt_1',
        title: 'Jaipur Cricket Championship 2026',
        sport: 'Cricket',
        format: 'T20 League',
        date: 'Sep 10 - Sep 20',
        venue: 'Jaipur International Ground',
        teamsCount: 16,
        status: 'Registration Open',
      ),
      const OrganizerEventItem(
        id: 'evt_2',
        title: 'Rajasthan State Futsal Super Cup',
        sport: 'Football',
        format: '5v5 Knockout',
        date: 'Sep 18 - Sep 22',
        venue: 'City Sports Arena',
        teamsCount: 24,
        status: 'Upcoming',
      ),
      const OrganizerEventItem(
        id: 'evt_3',
        title: 'Pink City Badminton Masters',
        sport: 'Badminton',
        format: 'Singles & Doubles',
        date: 'Oct 02 - Oct 05',
        venue: 'Racquet Club Jaipur',
        teamsCount: 32,
        status: 'Draft',
      ),
    ],
    upcomingMatches: [
      const OrganizerMatchItem(
        id: 'm_1',
        teamA: 'Jaipur Strikers XI',
        teamB: 'Royal Jaipur Kings',
        sport: 'Cricket',
        date: 'Tomorrow',
        time: '04:00 PM',
        venue: 'Ground A, Jaipur',
        status: 'Scheduled',
      ),
      const OrganizerMatchItem(
        id: 'm_2',
        teamA: 'Pink City Warriors',
        teamB: 'Desert Panthers FC',
        sport: 'Football',
        date: '31 Aug 2026',
        time: '06:30 PM',
        venue: 'Stadium Turf 2',
        status: 'Scheduled',
      ),
      const OrganizerMatchItem(
        id: 'm_3',
        teamA: 'Rambagh Titans',
        teamB: 'Malviya Lions',
        sport: 'Cricket',
        date: '01 Sep 2026',
        time: '02:00 PM',
        venue: 'Ground B, Jaipur',
        status: 'Scheduled',
      ),
    ],
    pendingActions: [
      const PendingActionItem(
        id: 'pa_1',
        title: '5 Team Registrations Pending Approval',
        subtitle: 'Jaipur Strikers, Desert Panthers & 3 others awaiting roster verification.',
        category: 'Team Approval',
        actionLabel: 'Review Teams',
      ),
      const PendingActionItem(
        id: 'pa_2',
        title: '12 Player Roster Cards Pending Verification',
        subtitle: 'Verify IDs and photo proofs for Player Registration.',
        category: 'Player Verification',
        actionLabel: 'Verify Players',
      ),
      const PendingActionItem(
        id: 'pa_3',
        title: '3 Past Matches Missing Final Scorecard',
        subtitle: 'Enter official scorekeeper results for Match #14, #15, #16.',
        category: 'Match Result',
        actionLabel: 'Update Results',
      ),
      const PendingActionItem(
        id: 'pa_4',
        title: 'Pink City Badminton Event Needs Schedule Publication',
        subtitle: 'Draws generated, publish fixtures for participants.',
        category: 'Publish Event',
        actionLabel: 'Publish Fixtures',
      ),
    ],
    recentActivities: [
      const ActivityItem(
        id: 'act_1',
        title: 'Created new tournament "Jaipur Cricket Championship 2026"',
        timeAgo: '10 mins ago',
        iconType: 'event_created',
      ),
      const ActivityItem(
        id: 'act_2',
        title: 'Approved team "Jaipur Strikers XI" for T20 League',
        timeAgo: '45 mins ago',
        iconType: 'team_approved',
      ),
      const ActivityItem(
        id: 'act_3',
        title: 'Verified 8 new player profiles in Pink City Warriors roster',
        timeAgo: '2 hours ago',
        iconType: 'player_registered',
      ),
      const ActivityItem(
        id: 'act_4',
        title: 'Assigned Suresh Kumar as Captain & Amit Sharma as Vice-Captain for Team #4',
        timeAgo: '3 hours ago',
        iconType: 'captain_assigned',
      ),
      const ActivityItem(
        id: 'act_5',
        title: 'Generated 16 match fixtures for Knockout Round 1',
        timeAgo: '5 hours ago',
        iconType: 'match_created',
      ),
      const ActivityItem(
        id: 'act_6',
        title: 'Updated match result: Royal Kings won by 24 runs',
        timeAgo: '1 day ago',
        iconType: 'result_updated',
      ),
      const ActivityItem(
        id: 'act_7',
        title: 'Published official tournament regulations and rulebook',
        timeAgo: '2 days ago',
        iconType: 'event_published',
      ),
    ],
    notifications: [
      const OrganizerNotificationItem(
        id: 'notif_1',
        title: 'New Team Registration: Jaipur Strikers XI',
        timeAgo: '12m ago',
        isRead: false,
      ),
      const OrganizerNotificationItem(
        id: 'notif_2',
        title: 'Scorekeeper submitted match #14 result sheet',
        timeAgo: '1h ago',
        isRead: false,
      ),
      const OrganizerNotificationItem(
        id: 'notif_3',
        title: 'Player transfer request received for Roster #8',
        timeAgo: '3h ago',
        isRead: true,
      ),
    ],
  );
});
