class QuietHours {
  final bool enabled;
  final String startTime; // e.g. "22:00"
  final String endTime; // e.g. "07:00"

  const QuietHours({
    required this.enabled,
    this.startTime = '22:00',
    this.endTime = '07:00',
  });
}

class NotificationPreference {
  final String userId;
  final bool pushEnabled;
  final bool inAppEnabled;
  final bool matchAlerts;
  final bool tournamentAlerts;
  final bool academyAlerts;
  final bool bookingAlerts;
  final bool marketplaceAlerts;
  final bool coachAlerts;
  final bool videoAlerts;
  final bool aiAlerts;
  final bool marketingEnabled;
  final QuietHours quietHours;

  const NotificationPreference({
    required this.userId,
    this.pushEnabled = true,
    this.inAppEnabled = true,
    this.matchAlerts = true,
    this.tournamentAlerts = true,
    this.academyAlerts = true,
    this.bookingAlerts = true,
    this.marketplaceAlerts = true,
    this.coachAlerts = true,
    this.videoAlerts = true,
    this.aiAlerts = true,
    this.marketingEnabled = false,
    this.quietHours = const QuietHours(enabled: false),
  });

  // Alias Getters for Backward Compatibility
  bool get matchesEnabled => matchAlerts;
  bool get tournamentsEnabled => tournamentAlerts;
  bool get academiesEnabled => academyAlerts;
  bool get coachesEnabled => coachAlerts;
  bool get groundsEnabled => bookingAlerts;
  bool get videoAnalysisEnabled => videoAlerts;
  bool get sportsNewsEnabled => true;

  NotificationPreference copyWith({
    String? userId,
    bool? pushEnabled,
    bool? inAppEnabled,
    bool? matchAlerts,
    bool? tournamentAlerts,
    bool? academyAlerts,
    bool? bookingAlerts,
    bool? marketplaceAlerts,
    bool? coachAlerts,
    bool? videoAlerts,
    bool? aiAlerts,
    bool? marketingEnabled,
    QuietHours? quietHours,
    // Alias params
    bool? matchesEnabled,
    bool? tournamentsEnabled,
    bool? academiesEnabled,
    bool? coachesEnabled,
    bool? groundsEnabled,
    bool? videoAnalysisEnabled,
    bool? sportsNewsEnabled,
  }) {
    return NotificationPreference(
      userId: userId ?? this.userId,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      inAppEnabled: inAppEnabled ?? this.inAppEnabled,
      matchAlerts: matchAlerts ?? matchesEnabled ?? this.matchAlerts,
      tournamentAlerts:
          tournamentAlerts ?? tournamentsEnabled ?? this.tournamentAlerts,
      academyAlerts: academyAlerts ?? academiesEnabled ?? this.academyAlerts,
      bookingAlerts: bookingAlerts ?? groundsEnabled ?? this.bookingAlerts,
      marketplaceAlerts: marketplaceAlerts ?? this.marketplaceAlerts,
      coachAlerts: coachAlerts ?? coachesEnabled ?? this.coachAlerts,
      videoAlerts: videoAlerts ?? videoAnalysisEnabled ?? this.videoAlerts,
      aiAlerts: aiAlerts ?? this.aiAlerts,
      marketingEnabled: marketingEnabled ?? this.marketingEnabled,
      quietHours: quietHours ?? this.quietHours,
    );
  }
}
