enum TournamentStatus {
  draft,
  registrationOpen,
  registrationClosed,
  ongoing,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case TournamentStatus.draft:
        return 'Draft';
      case TournamentStatus.registrationOpen:
        return 'Registration Open';
      case TournamentStatus.registrationClosed:
        return 'Registration Closed';
      case TournamentStatus.ongoing:
        return 'Ongoing';
      case TournamentStatus.completed:
        return 'Completed';
      case TournamentStatus.cancelled:
        return 'Cancelled';
    }
  }

  String toBackendString() {
    switch (this) {
      case TournamentStatus.draft:
        return 'DRAFT';
      case TournamentStatus.registrationOpen:
        return 'REGISTRATION_OPEN';
      case TournamentStatus.registrationClosed:
        return 'REGISTRATION_CLOSED';
      case TournamentStatus.ongoing:
        return 'ONGOING';
      case TournamentStatus.completed:
        return 'COMPLETED';
      case TournamentStatus.cancelled:
        return 'CANCELLED';
    }
  }
}

enum TournamentVerificationStatus {
  unverified,
  pending,
  verified,
  rejected;

  String get label {
    switch (this) {
      case TournamentVerificationStatus.unverified:
        return 'Unverified';
      case TournamentVerificationStatus.pending:
        return 'Pending Verification';
      case TournamentVerificationStatus.verified:
        return 'Official Verified';
      case TournamentVerificationStatus.rejected:
        return 'Rejected';
    }
  }
}

enum TournamentLevel {
  local,
  academy,
  district,
  state,
  national;

  String get label {
    switch (this) {
      case TournamentLevel.local:
        return 'Local Community';
      case TournamentLevel.academy:
        return 'Academy Level';
      case TournamentLevel.district:
        return 'District Level';
      case TournamentLevel.state:
        return 'State Championship';
      case TournamentLevel.national:
        return 'National Tournament';
    }
  }
}

enum ParticipantType {
  individual,
  team,
  doubles;

  String get label {
    switch (this) {
      case ParticipantType.individual:
        return 'Individual Player';
      case ParticipantType.team:
        return 'Team Squad';
      case ParticipantType.doubles:
        return 'Doubles Pair';
    }
  }
}

enum CompetitionFormat {
  knockout,
  league,
  roundRobin,
  groupKnockout;

  String get label {
    switch (this) {
      case CompetitionFormat.knockout:
        return 'Knockout Tournament';
      case CompetitionFormat.league:
        return 'League Tournament';
      case CompetitionFormat.roundRobin:
        return 'Round Robin';
      case CompetitionFormat.groupKnockout:
        return 'Group Stage + Knockout';
    }
  }
}

typedef TournamentType = CompetitionFormat;

enum RegistrationType {
  individual,
  team;

  String get label {
    switch (this) {
      case RegistrationType.individual:
        return 'Individual Player Registration';
      case RegistrationType.team:
        return 'Full Team Registration';
    }
  }
}

enum TournamentRegistrationStatus {
  pending,
  confirmed,
  waitlisted,
  cancelled,
  rejected;

  String get label {
    switch (this) {
      case TournamentRegistrationStatus.pending:
        return 'Pending';
      case TournamentRegistrationStatus.confirmed:
        return 'Confirmed';
      case TournamentRegistrationStatus.waitlisted:
        return 'Waitlisted';
      case TournamentRegistrationStatus.cancelled:
        return 'Cancelled';
      case TournamentRegistrationStatus.rejected:
        return 'Rejected';
    }
  }
}

enum RegistrationStatus {
  draft,
  pending,
  paymentPending,
  submitted,
  approved,
  rejected,
  cancelled;

  String get label {
    switch (this) {
      case RegistrationStatus.draft:
        return 'Draft';
      case RegistrationStatus.pending:
        return 'Pending Review';
      case RegistrationStatus.paymentPending:
        return 'Payment Pending';
      case RegistrationStatus.submitted:
        return 'Submitted';
      case RegistrationStatus.approved:
        return 'Approved';
      case RegistrationStatus.rejected:
        return 'Rejected';
      case RegistrationStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum TeamMemberRole {
  captain,
  player,
  substitute;

  String get label {
    switch (this) {
      case TeamMemberRole.captain:
        return 'Captain';
      case TeamMemberRole.player:
        return 'Regular Player';
      case TeamMemberRole.substitute:
        return 'Substitute';
    }
  }
}

enum MatchResultType {
  win,
  draw,
  walkover,
  retired,
  noResult;

  String get label {
    switch (this) {
      case MatchResultType.win:
        return 'Win';
      case MatchResultType.draw:
        return 'Draw';
      case MatchResultType.walkover:
        return 'Walkover';
      case MatchResultType.retired:
        return 'Retired';
      case MatchResultType.noResult:
        return 'No Result';
    }
  }
}

enum MatchStage {
  groupStage,
  roundOf16,
  quarterFinal,
  semiFinal,
  thirdPlace,
  finalMatch;

  String get label {
    switch (this) {
      case MatchStage.groupStage:
        return 'Group Stage';
      case MatchStage.roundOf16:
        return 'Round of 16';
      case MatchStage.quarterFinal:
        return 'Quarter Final';
      case MatchStage.semiFinal:
        return 'Semi Final';
      case MatchStage.thirdPlace:
        return '3rd Place Playoff';
      case MatchStage.finalMatch:
        return 'Final';
    }
  }
}

enum OfficialRole {
  mainUmpire,
  referee,
  scorer,
  lineJudge,
  matchCommissioner;

  String get label {
    switch (this) {
      case OfficialRole.mainUmpire:
        return 'Main Umpire';
      case OfficialRole.referee:
        return 'Head Referee';
      case OfficialRole.scorer:
        return 'Official Scorer';
      case OfficialRole.lineJudge:
        return 'Line Judge';
      case OfficialRole.matchCommissioner:
        return 'Match Commissioner';
    }
  }
}

enum TournamentSortOption {
  recommended,
  nearest,
  startingSoon,
  mostPopular,
  registrationClosingSoon;

  String get label {
    switch (this) {
      case TournamentSortOption.recommended:
        return 'Recommended';
      case TournamentSortOption.nearest:
        return 'Nearest Distance';
      case TournamentSortOption.startingSoon:
        return 'Starting Soon';
      case TournamentSortOption.mostPopular:
        return 'Most Popular';
      case TournamentSortOption.registrationClosingSoon:
        return 'Registration Closing Soon';
    }
  }
}
