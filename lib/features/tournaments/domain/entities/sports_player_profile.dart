class SportsPlayerProfile {
  final String userId;
  final String name;
  final String avatar;
  final String sportId;
  final String position;
  final String skillLevel;
  final String preferredHand;
  final int experienceYears;
  final Map<String, dynamic> statistics;

  const SportsPlayerProfile({
    required this.userId,
    required this.name,
    required this.avatar,
    required this.sportId,
    required this.position,
    required this.skillLevel,
    this.preferredHand = 'Right',
    required this.experienceYears,
    this.statistics = const {},
  });
}
