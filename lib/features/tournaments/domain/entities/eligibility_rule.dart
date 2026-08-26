class EligibilityRule {
  final String id;
  final String competitionId;
  final int minAge;
  final int maxAge;
  final String skillLevel;
  final int maxTeamSize;
  final String? genderCategory;

  const EligibilityRule({
    required this.id,
    required this.competitionId,
    this.minAge = 16,
    this.maxAge = 45,
    this.skillLevel = 'Open',
    required this.maxTeamSize,
    this.genderCategory,
  });
}
