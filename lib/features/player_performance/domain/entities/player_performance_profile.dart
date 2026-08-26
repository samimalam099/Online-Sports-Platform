class PlayerPerformanceProfile {
  final String id;
  final String playerId;
  final String primarySport;
  final List<String> secondarySports;
  final String skillLevel; // beginner, intermediate, advanced, elite
  final int experienceYears;
  final String preferredPosition;
  final String goalsSummary;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PlayerPerformanceProfile({
    required this.id,
    required this.playerId,
    required this.primarySport,
    this.secondarySports = const [],
    required this.skillLevel,
    required this.experienceYears,
    required this.preferredPosition,
    required this.goalsSummary,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'primarySport': primarySport,
      'secondarySports': secondarySports,
      'skillLevel': skillLevel,
      'experienceYears': experienceYears,
      'preferredPosition': preferredPosition,
      'goalsSummary': goalsSummary,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PlayerPerformanceProfile.fromJson(Map<String, dynamic> json) {
    return PlayerPerformanceProfile(
      id: json['id'] as String? ?? '',
      playerId: json['playerId'] as String? ?? '',
      primarySport: json['primarySport'] as String? ?? 'badminton',
      secondarySports: (json['secondarySports'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      skillLevel: json['skillLevel'] as String? ?? 'intermediate',
      experienceYears: json['experienceYears'] as int? ?? 2,
      preferredPosition: json['preferredPosition'] as String? ?? 'Single',
      goalsSummary: json['goalsSummary'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
