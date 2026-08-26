class AcademySport {
  final String id;
  final String academyId;
  final String sportId;
  final List<String> skillLevels;
  final String status; // active, inactive

  const AcademySport({
    required this.id,
    required this.academyId,
    required this.sportId,
    required this.skillLevels,
    this.status = 'active',
  });
}
