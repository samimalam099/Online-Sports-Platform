import 'skill_level.dart';

class SportInterest {
  final String sportId;
  final String sportName;
  final double interestScore; // 0.0 to 100.0
  final SkillLevel skillLevel;
  final int priority;
  final DateTime lastActiveAt;

  const SportInterest({
    required this.sportId,
    required this.sportName,
    this.interestScore = 50.0,
    this.skillLevel = SkillLevel.beginner,
    this.priority = 1,
    required this.lastActiveAt,
  });

  SportInterest copyWith({
    String? sportId,
    String? sportName,
    double? interestScore,
    SkillLevel? skillLevel,
    int? priority,
    DateTime? lastActiveAt,
  }) {
    return SportInterest(
      sportId: sportId ?? this.sportId,
      sportName: sportName ?? this.sportName,
      interestScore: interestScore ?? this.interestScore,
      skillLevel: skillLevel ?? this.skillLevel,
      priority: priority ?? this.priority,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
