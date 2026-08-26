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
  final bool matchesEnabled;
  final bool tournamentsEnabled;
  final bool academiesEnabled;
  final bool coachesEnabled;
  final bool groundsEnabled;
  final bool marketplaceEnabled;
  final bool videoAnalysisEnabled;
  final bool sportsNewsEnabled;
  final bool marketingEnabled;
  final QuietHours quietHours;

  const NotificationPreference({
    required this.userId,
    this.matchesEnabled = true,
    this.tournamentsEnabled = true,
    this.academiesEnabled = true,
    this.coachesEnabled = true,
    this.groundsEnabled = true,
    this.marketplaceEnabled = true,
    this.videoAnalysisEnabled = true,
    this.sportsNewsEnabled = true,
    this.marketingEnabled = false, // Marketing disabled by default
    this.quietHours = const QuietHours(enabled: false),
  });

  NotificationPreference copyWith({
    String? userId,
    bool? matchesEnabled,
    bool? tournamentsEnabled,
    bool? academiesEnabled,
    bool? coachesEnabled,
    bool? groundsEnabled,
    bool? marketplaceEnabled,
    bool? videoAnalysisEnabled,
    bool? sportsNewsEnabled,
    bool? marketingEnabled,
    QuietHours? quietHours,
  }) {
    return NotificationPreference(
      userId: userId ?? this.userId,
      matchesEnabled: matchesEnabled ?? this.matchesEnabled,
      tournamentsEnabled: tournamentsEnabled ?? this.tournamentsEnabled,
      academiesEnabled: academiesEnabled ?? this.academiesEnabled,
      coachesEnabled: coachesEnabled ?? this.coachesEnabled,
      groundsEnabled: groundsEnabled ?? this.groundsEnabled,
      marketplaceEnabled: marketplaceEnabled ?? this.marketplaceEnabled,
      videoAnalysisEnabled: videoAnalysisEnabled ?? this.videoAnalysisEnabled,
      sportsNewsEnabled: sportsNewsEnabled ?? this.sportsNewsEnabled,
      marketingEnabled: marketingEnabled ?? this.marketingEnabled,
      quietHours: quietHours ?? this.quietHours,
    );
  }
}
