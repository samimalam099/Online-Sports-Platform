import 'tournament_announcement.dart';
import 'tournament_enums.dart';
import 'tournament_organizer.dart';

class Tournament {
  final String id;
  final String name;
  final String sportId;
  final String sportName;
  final String coverImage;
  final String description;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final String startDate;
  final String endDate;
  final String registrationDeadline;
  final TournamentStatus status;
  final TournamentType tournamentType;
  final RegistrationType allowedRegistrationType;
  final int maxTeams;
  final int currentRegisteredTeams;
  final int entryFeeInPaise;
  final String prizePoolText;
  final String rulesSummary;
  final TournamentOrganizer organizer;
  final String venueId;
  final String venueName;
  final List<TournamentAnnouncement> announcements;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Tournament({
    required this.id,
    required this.name,
    required this.sportId,
    required this.sportName,
    required this.coverImage,
    required this.description,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.startDate,
    required this.endDate,
    required this.registrationDeadline,
    required this.status,
    required this.tournamentType,
    required this.allowedRegistrationType,
    required this.maxTeams,
    required this.currentRegisteredTeams,
    required this.entryFeeInPaise,
    required this.prizePoolText,
    required this.rulesSummary,
    required this.organizer,
    required this.venueId,
    required this.venueName,
    this.announcements = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isRegistrationOpen => status == TournamentStatus.registrationOpen;
}
