enum TournamentStatus {
  draft,
  upcoming,
  registrationOpen,
  registrationClosed,
  ongoing,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case TournamentStatus.draft:
        return 'Draft';
      case TournamentStatus.upcoming:
        return 'Upcoming';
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
}

enum TournamentType {
  league,
  roundRobin,
  knockout,
  groupAndKnockout;

  String get label {
    switch (this) {
      case TournamentType.league:
        return 'League Tournament';
      case TournamentType.roundRobin:
        return 'Round Robin';
      case TournamentType.knockout:
        return 'Knockout Tournament';
      case TournamentType.groupAndKnockout:
        return 'Group Stage + Knockout';
    }
  }
}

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
