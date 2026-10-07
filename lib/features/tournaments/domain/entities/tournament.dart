import 'tournament_announcement.dart';
import 'tournament_enums.dart';
import 'tournament_organizer.dart';

class Tournament {
  final String id;
  final String organizerId;
  final String name;
  final String description;
  final String sportId;
  final String sportName;
  final TournamentLevel level;
  final CompetitionFormat format;
  final ParticipantType participantType;
  final String location;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final String venueId;
  final String venueName;
  final String startDate;
  final String endDate;
  final String registrationStart;
  final String registrationEnd;
  final int maxParticipants;
  final int currentRegisteredTeams;
  final int entryFee; // Entry fee in Rupees or lowest denomination
  final int entryFeeInPaise;
  final String currency;
  final TournamentStatus status;
  final TournamentVerificationStatus verificationStatus;
  final String coverImage;
  final String prizePoolText;
  final String categoryAgeGroup;
  final String rulesSummary;
  final TournamentOrganizer organizer;
  final bool isOfficialVerified;
  final List<TournamentAnnouncement> announcements;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Tournament({
    required this.id,
    required this.organizerId,
    required this.name,
    required this.description,
    required this.sportId,
    required this.sportName,
    required this.level,
    required this.format,
    this.participantType = ParticipantType.team,
    required this.location,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.venueId,
    required this.venueName,
    required this.startDate,
    required this.endDate,
    required this.registrationStart,
    required this.registrationEnd,
    required this.maxParticipants,
    required this.currentRegisteredTeams,
    required this.entryFee,
    required this.entryFeeInPaise,
    this.currency = 'INR',
    required this.status,
    required this.verificationStatus,
    required this.coverImage,
    required this.prizePoolText,
    this.categoryAgeGroup = 'Open Category',
    required this.rulesSummary,
    required this.organizer,
    this.isOfficialVerified = true,
    this.announcements = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  // Legacy & Alias Getters for Backward Compatibility
  String get registrationDeadline => registrationEnd;
  CompetitionFormat get tournamentType => format;
  RegistrationType get allowedRegistrationType =>
      participantType == ParticipantType.individual
          ? RegistrationType.individual
          : RegistrationType.team;
  int get maxTeams => maxParticipants;

  bool get isRegistrationFull => currentRegisteredTeams >= maxTeams;
  bool get isRegistrationOpen =>
      status == TournamentStatus.registrationOpen && !isRegistrationFull;
  bool get isVerified =>
      verificationStatus == TournamentVerificationStatus.verified;
}
