class SportsPlayerProfile {
  final String userId;
  final String name;
  final String avatar;
  final String sportId;
  final String position;
  final String skillLevel;
  final String preferredHand;
  final int experienceYears;
  final int age;
  final String phone;
  final String email;
  final int jerseyNumber;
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
    this.age = 24,
    this.phone = '+91 98765 43210',
    this.email = 'player@sportsplatform.com',
    this.jerseyNumber = 7,
    this.statistics = const {},
  });
}
