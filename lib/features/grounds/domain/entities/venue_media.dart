enum VenueMediaType {
  cover,
  gallery,
  facility,
}

class VenueMedia {
  final String id;
  final String venueId;
  final VenueMediaType type;
  final String url;
  final String thumbnailUrl;
  final String status; // pending, approved, rejected

  const VenueMedia({
    required this.id,
    required this.venueId,
    required this.type,
    required this.url,
    required this.thumbnailUrl,
    this.status = 'approved',
  });
}
