import 'ground_enums.dart';

class BookableResource {
  final String id;
  final String venueId;
  final String name; // e.g. "Court 1", "Court 2", "Cricket Pitch A"
  final String sportId; // e.g. "badminton", "cricket", "tennis"
  final ResourceType resourceType;
  final IndoorOutdoorType indoorOutdoor;
  final int capacity;
  final String description;
  final bool isActive;
  final int hourlyPriceInPaise;

  const BookableResource({
    required this.id,
    required this.venueId,
    required this.name,
    required this.sportId,
    required this.resourceType,
    required this.indoorOutdoor,
    required this.capacity,
    required this.description,
    required this.isActive,
    required this.hourlyPriceInPaise,
  });
}
