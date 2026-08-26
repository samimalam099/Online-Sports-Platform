enum EntryType {
  individual,
  team,
  both,
}

class TournamentProfile {
  final String competitionId;
  final String description;
  final String logo;
  final String coverImage;
  final String rules;
  final String category;
  final String skillLevel;
  final int maxParticipants;
  final EntryType entryType;
  final double registrationFee;
  final String currency;
  final String verificationStatus; // unverified, pending, verified, rejected

  const TournamentProfile({
    required this.competitionId,
    required this.description,
    required this.logo,
    required this.coverImage,
    required this.rules,
    required this.category,
    required this.skillLevel,
    required this.maxParticipants,
    this.entryType = EntryType.team,
    required this.registrationFee,
    this.currency = 'INR',
    this.verificationStatus = 'verified',
  });

  bool get isVerified => verificationStatus == 'verified';
}
