class VenueFacility {
  final String id;
  final String venueId;
  final String name;
  final String description;
  final bool available;

  const VenueFacility({
    required this.id,
    required this.venueId,
    required this.name,
    required this.description,
    this.available = true,
  });
}
