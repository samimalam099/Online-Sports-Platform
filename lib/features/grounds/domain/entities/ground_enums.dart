enum IndoorOutdoorType {
  indoor,
  outdoor,
  both;

  String get displayName {
    switch (this) {
      case IndoorOutdoorType.indoor:
        return 'Indoor';
      case IndoorOutdoorType.outdoor:
        return 'Outdoor';
      case IndoorOutdoorType.both:
        return 'Indoor & Outdoor';
    }
  }

  static IndoorOutdoorType fromString(String val) {
    switch (val.toLowerCase().trim()) {
      case 'indoor':
        return IndoorOutdoorType.indoor;
      case 'outdoor':
        return IndoorOutdoorType.outdoor;
      default:
        return IndoorOutdoorType.both;
    }
  }
}

enum ResourceType {
  court,
  ground,
  field,
  track,
  arena;

  String get displayName {
    switch (this) {
      case ResourceType.court:
        return 'Court';
      case ResourceType.ground:
        return 'Ground';
      case ResourceType.field:
        return 'Field';
      case ResourceType.track:
        return 'Track';
      case ResourceType.arena:
        return 'Arena';
    }
  }

  static ResourceType fromString(String val) {
    switch (val.toLowerCase().trim()) {
      case 'court':
        return ResourceType.court;
      case 'ground':
        return ResourceType.ground;
      case 'field':
        return ResourceType.field;
      case 'track':
        return ResourceType.track;
      default:
        return ResourceType.arena;
    }
  }
}

enum SlotStatus {
  available,
  selected,
  booked,
  blocked,
  closed,
  expired;

  bool get isBookable => this == SlotStatus.available;
}

enum ReservationStatus {
  reserved,
  confirmed,
  expired,
  cancelled;

  bool get isActive => this == ReservationStatus.reserved;
}

enum GroundBookingStatus {
  pending,
  paymentPending,
  confirmed,
  cancelled,
  completed,
  expired;

  String get displayName {
    switch (this) {
      case GroundBookingStatus.pending:
        return 'Pending';
      case GroundBookingStatus.paymentPending:
        return 'Payment Pending';
      case GroundBookingStatus.confirmed:
        return 'Confirmed';
      case GroundBookingStatus.cancelled:
        return 'Cancelled';
      case GroundBookingStatus.completed:
        return 'Completed';
      case GroundBookingStatus.expired:
        return 'Expired';
    }
  }
}

enum VenueSortOption {
  recommended,
  nearest,
  highestRated,
  lowestPrice,
  highestPrice,
  mostAvailable;

  String get label {
    switch (this) {
      case VenueSortOption.recommended:
        return 'Recommended';
      case VenueSortOption.nearest:
        return 'Nearest';
      case VenueSortOption.highestRated:
        return 'Highest Rated';
      case VenueSortOption.lowestPrice:
        return 'Lowest Price';
      case VenueSortOption.highestPrice:
        return 'Highest Price';
      case VenueSortOption.mostAvailable:
        return 'Most Available';
    }
  }
}
