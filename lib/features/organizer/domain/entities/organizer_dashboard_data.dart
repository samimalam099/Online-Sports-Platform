class OrganizerDashboardData {
  final int totalEvents;
  final int activeEvents;
  final int upcomingMatchesCount;
  final int registeredTeamsCount;
  final int registeredPlayersCount;
  final int completedMatchesCount;
  final int pendingApprovalsCount;
  final List<OrganizerEventItem> upcomingEvents;
  final List<OrganizerMatchItem> upcomingMatches;
  final List<PendingActionItem> pendingActions;
  final List<ActivityItem> recentActivities;
  final List<OrganizerNotificationItem> notifications;

  const OrganizerDashboardData({
    required this.totalEvents,
    required this.activeEvents,
    required this.upcomingMatchesCount,
    required this.registeredTeamsCount,
    required this.registeredPlayersCount,
    required this.completedMatchesCount,
    required this.pendingApprovalsCount,
    required this.upcomingEvents,
    required this.upcomingMatches,
    required this.pendingActions,
    required this.recentActivities,
    required this.notifications,
  });
}

class OrganizerEventItem {
  final String id;
  final String title;
  final String sport;
  final String format;
  final String date;
  final String venue;
  final int teamsCount;
  final String status;

  const OrganizerEventItem({
    required this.id,
    required this.title,
    required this.sport,
    required this.format,
    required this.date,
    required this.venue,
    required this.teamsCount,
    required this.status,
  });
}

class OrganizerMatchItem {
  final String id;
  final String teamA;
  final String teamB;
  final String sport;
  final String date;
  final String time;
  final String venue;
  final String status;

  const OrganizerMatchItem({
    required this.id,
    required this.teamA,
    required this.teamB,
    required this.sport,
    required this.date,
    required this.time,
    required this.venue,
    required this.status,
  });
}

class PendingActionItem {
  final String id;
  final String? tournamentId;
  final String title;
  final String subtitle;
  final String category;
  final String actionLabel;
  final bool isApproved;
  final String? teamName;
  final String? teamLogo;
  final String? tournamentName;
  final String? captainName;
  final String? captainMobile;
  final List<Map<String, dynamic>>? rosterPlayers;

  const PendingActionItem({
    required this.id,
    this.tournamentId,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.actionLabel,
    this.isApproved = false,
    this.teamName,
    this.teamLogo,
    this.tournamentName,
    this.captainName,
    this.captainMobile,
    this.rosterPlayers,
  });
}

class ActivityItem {
  final String id;
  final String title;
  final String timeAgo;
  final String iconType;

  const ActivityItem({
    required this.id,
    required this.title,
    required this.timeAgo,
    required this.iconType,
  });
}

class OrganizerNotificationItem {
  final String id;
  final String title;
  final String timeAgo;
  final bool isRead;

  const OrganizerNotificationItem({
    required this.id,
    required this.title,
    required this.timeAgo,
    this.isRead = false,
  });
}
