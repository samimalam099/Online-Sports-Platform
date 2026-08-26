enum CompetitionType {
  tournament,
  league,
  friendly,
  localMatchSeries,
}

enum CompetitionStatus {
  draft,
  registrationOpen,
  registrationClosed,
  ongoing,
  completed,
  cancelled,
}

class Competition {
  final String id;
  final String name;
  final String sportId;
  final CompetitionType type;
  final CompetitionStatus status;
  final String organizerId;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime registrationOpenDate;
  final DateTime registrationCloseDate;

  const Competition({
    required this.id,
    required this.name,
    required this.sportId,
    required this.type,
    this.status = CompetitionStatus.registrationOpen,
    required this.organizerId,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.registrationOpenDate,
    required this.registrationCloseDate,
  });

  bool get isRegistrationOpen =>
      status == CompetitionStatus.registrationOpen &&
      DateTime.now().isAfter(registrationOpenDate) &&
      DateTime.now().isBefore(registrationCloseDate);
}
