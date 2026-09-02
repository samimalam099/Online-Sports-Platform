enum UserRole {
  player,
  captain,
  coach,
  academyOwner,
  groundOwner,
  organizer,
  seller,
  admin,
}

extension UserRoleX on UserRole {
  String get value {
    switch (this) {
      case UserRole.player:
        return 'PLAYER';
      case UserRole.captain:
        return 'CAPTAIN';
      case UserRole.coach:
        return 'COACH';
      case UserRole.academyOwner:
        return 'ACADEMY_OWNER';
      case UserRole.groundOwner:
        return 'GROUND_OWNER';
      case UserRole.organizer:
        return 'ORGANIZER';
      case UserRole.seller:
        return 'SELLER';
      case UserRole.admin:
        return 'ADMIN';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.player:
        return 'Player';
      case UserRole.captain:
        return 'Team Captain';
      case UserRole.coach:
        return 'Coach';
      case UserRole.academyOwner:
        return 'Academy Owner';
      case UserRole.groundOwner:
        return 'Ground Owner';
      case UserRole.organizer:
        return 'Tournament Organizer';
      case UserRole.seller:
        return 'Sports Equipment Seller';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  String get description {
    switch (this) {
      case UserRole.player:
        return 'Book grounds, join academies, find matches & track your sports profile.';
      case UserRole.captain:
        return 'Manage team roster, challenge opposing teams & register for tournaments.';
      case UserRole.coach:
        return 'Offer coaching sessions, manage trainees & showcase qualifications.';
      case UserRole.academyOwner:
        return 'List your academy, manage batches, coaches & student admissions.';
      case UserRole.groundOwner:
        return 'List indoor/outdoor sports courts, manage slots & track bookings.';
      case UserRole.organizer:
        return 'Host local and national sports tournaments, manage draws & fixtures.';
      case UserRole.seller:
        return 'Sell sports equipment, footwear & merchandise on the marketplace.';
      case UserRole.admin:
        return 'Platform administration, verification & system management.';
    }
  }

  static UserRole fromString(String roleStr) {
    switch (roleStr.toUpperCase()) {
      case 'PLAYER':
        return UserRole.player;
      case 'CAPTAIN':
        return UserRole.captain;
      case 'COACH':
        return UserRole.coach;
      case 'ACADEMY_OWNER':
        return UserRole.academyOwner;
      case 'GROUND_OWNER':
        return UserRole.groundOwner;
      case 'ORGANIZER':
        return UserRole.organizer;
      case 'SELLER':
        return UserRole.seller;
      case 'ADMIN':
        return UserRole.admin;
      default:
        return UserRole.player;
    }
  }
}
