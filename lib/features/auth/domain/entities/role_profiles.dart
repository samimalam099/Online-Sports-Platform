class CoachProfileEntity {
  final String coachId;
  final String title;
  final int experienceYears;
  final bool isVerified;

  const CoachProfileEntity({
    required this.coachId,
    required this.title,
    required this.experienceYears,
    required this.isVerified,
  });
}

class AcademyOwnerProfileEntity {
  final String ownerId;
  final List<String> academyIds;

  const AcademyOwnerProfileEntity({
    required this.ownerId,
    required this.academyIds,
  });
}

class GroundOwnerProfileEntity {
  final String ownerId;
  final List<String> groundIds;

  const GroundOwnerProfileEntity({
    required this.ownerId,
    required this.groundIds,
  });
}

class OrganizerProfileEntity {
  final String organizerId;
  final String organizationName;

  const OrganizerProfileEntity({
    required this.organizerId,
    required this.organizationName,
  });
}

class SellerProfileEntity {
  final String sellerId;
  final String storeName;

  const SellerProfileEntity({
    required this.sellerId,
    required this.storeName,
  });
}
