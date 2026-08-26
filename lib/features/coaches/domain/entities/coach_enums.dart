enum CoachingType {
  oneToOne,
  group,
  online,
  academy,
  homeVisit;

  String get displayName {
    switch (this) {
      case CoachingType.oneToOne:
        return '1-to-1 Personal';
      case CoachingType.group:
        return 'Group Training';
      case CoachingType.online:
        return 'Online Video Session';
      case CoachingType.academy:
        return 'Academy Batch';
      case CoachingType.homeVisit:
        return 'Home Visit';
    }
  }

  static CoachingType fromString(String val) {
    switch (val.toLowerCase().trim()) {
      case 'onetoone':
      case '1-to-1':
        return CoachingType.oneToOne;
      case 'group':
        return CoachingType.group;
      case 'online':
        return CoachingType.online;
      case 'academy':
        return CoachingType.academy;
      default:
        return CoachingType.homeVisit;
    }
  }
}

enum SkillLevel {
  beginner,
  intermediate,
  advanced,
  professional;

  String get displayName {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.advanced:
        return 'Advanced';
      case SkillLevel.professional:
        return 'Professional / Elite';
    }
  }
}

enum CoachBookingStatus {
  pending,
  paymentPending,
  confirmed,
  cancelled,
  completed,
  expired;

  String get displayName {
    switch (this) {
      case CoachBookingStatus.pending:
        return 'Pending';
      case CoachBookingStatus.paymentPending:
        return 'Payment Pending';
      case CoachBookingStatus.confirmed:
        return 'Confirmed';
      case CoachBookingStatus.cancelled:
        return 'Cancelled';
      case CoachBookingStatus.completed:
        return 'Completed';
      case CoachBookingStatus.expired:
        return 'Expired';
    }
  }
}

enum VerificationStatus {
  unverified,
  pending,
  verified,
  rejected,
  expired;

  String get label {
    switch (this) {
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.pending:
        return 'Pending Verification';
      case VerificationStatus.rejected:
        return 'Rejected';
      case VerificationStatus.expired:
        return 'Expired';
      case VerificationStatus.unverified:
        return 'Unverified';
    }
  }
}

enum VerificationType {
  identity,
  qualification,
  experience,
  academyAssociation;
}

enum CoachSortOption {
  recommended,
  nearest,
  highestRated,
  mostExperienced,
  lowestPrice,
  highestPrice,
  mostAvailable;

  String get label {
    switch (this) {
      case CoachSortOption.recommended:
        return 'Recommended';
      case CoachSortOption.nearest:
        return 'Nearest';
      case CoachSortOption.highestRated:
        return 'Highest Rated';
      case CoachSortOption.mostExperienced:
        return 'Most Experienced';
      case CoachSortOption.lowestPrice:
        return 'Lowest Price';
      case CoachSortOption.highestPrice:
        return 'Highest Price';
      case CoachSortOption.mostAvailable:
        return 'Most Available';
    }
  }
}

enum ReportCategory {
  incorrectInfo,
  impersonation,
  inappropriateBehavior,
  fraud,
  other;

  String get label {
    switch (this) {
      case ReportCategory.incorrectInfo:
        return 'Incorrect Information';
      case ReportCategory.impersonation:
        return 'Impersonation';
      case ReportCategory.inappropriateBehavior:
        return 'Inappropriate Behavior';
      case ReportCategory.fraud:
        return 'Fraud / Scam';
      case ReportCategory.other:
        return 'Other Issue';
    }
  }
}
