class AcademyFacility {
  final String id;
  final String academyId;
  final String name;
  final String description;
  final bool available;
  final List<String> images;

  const AcademyFacility({
    required this.id,
    required this.academyId,
    required this.name,
    required this.description,
    this.available = true,
    this.images = const [],
  });
}
