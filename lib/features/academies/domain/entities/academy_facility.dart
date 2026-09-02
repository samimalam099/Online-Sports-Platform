enum FacilityAccessPolicy {
  public,
  membersOnly,
}

enum FacilityBookingType {
  facilityBooking,
  trainingSession,
  practiceSession,
}

class AcademyFacility {
  final String id;
  final String academyId;
  final String venueId;
  final String name;
  final String sportId;
  final String description;
  final int capacity;
  final String pricingRule;
  final FacilityAccessPolicy accessPolicy;
  final List<FacilityBookingType> supportedBookingTypes;
  final String status;
  final bool available;
  final List<String> images;

  const AcademyFacility({
    required this.id,
    required this.academyId,
    required this.venueId,
    required this.name,
    required this.sportId,
    required this.description,
    this.capacity = 10,
    this.pricingRule = 'Standard Hourly Rate',
    this.accessPolicy = FacilityAccessPolicy.public,
    this.supportedBookingTypes = const [
      FacilityBookingType.facilityBooking,
      FacilityBookingType.practiceSession,
    ],
    this.status = 'active',
    this.available = true,
    this.images = const [],
  });

  bool get isMembersOnly => accessPolicy == FacilityAccessPolicy.membersOnly;
}
