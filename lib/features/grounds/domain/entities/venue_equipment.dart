class VenueEquipment {
  final String id;
  final String venueId;
  final String name;
  final int pricePerSessionInPaise;
  final int availableCount;

  const VenueEquipment({
    required this.id,
    required this.venueId,
    required this.name,
    required this.pricePerSessionInPaise,
    required this.availableCount,
  });
}
