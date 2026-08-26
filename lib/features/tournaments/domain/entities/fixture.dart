enum FixtureStatus {
  scheduled,
  live,
  completed,
  cancelled,
  postponed,
}

class Fixture {
  final String id;
  final String competitionId;
  final String round; // Quarter Final, Semi Final, Final, Round 1
  final String? groupId;
  final String homeParticipantId;
  final String homeParticipantName;
  final String awayParticipantId;
  final String awayParticipantName;
  final DateTime scheduledAt;
  final String venueId;
  final String venueName;
  final FixtureStatus status;
  final String? matchId;

  const Fixture({
    required this.id,
    required this.competitionId,
    required this.round,
    this.groupId,
    required this.homeParticipantId,
    required this.homeParticipantName,
    required this.awayParticipantId,
    required this.awayParticipantName,
    required this.scheduledAt,
    required this.venueId,
    required this.venueName,
    this.status = FixtureStatus.scheduled,
    this.matchId,
  });
}
