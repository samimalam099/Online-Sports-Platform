import 'match_enums.dart';
import 'match_event.dart';
import 'match_score.dart';

class SportsMatch {
  final String id;
  final String? tournamentId;
  final String? tournamentName;
  final String sportId;
  final String sportName;
  final String teamAId;
  final String teamAName;
  final String teamALogo;
  final String teamBId;
  final String teamBName;
  final String teamBLogo;
  final String venueId;
  final String venueName;
  final String venueAddress;
  final double latitude;
  final double longitude;
  final String scheduledDate;
  final String startTime;
  final String endTime;
  final MatchType matchType;
  final FixtureRound round;
  final MatchStatus status;
  final MatchScore? score;
  final List<MatchEvent> events;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SportsMatch({
    required this.id,
    this.tournamentId,
    this.tournamentName,
    required this.sportId,
    required this.sportName,
    required this.teamAId,
    required this.teamAName,
    required this.teamALogo,
    required this.teamBId,
    required this.teamBName,
    required this.teamBLogo,
    required this.venueId,
    required this.venueName,
    required this.venueAddress,
    required this.latitude,
    required this.longitude,
    required this.scheduledDate,
    required this.startTime,
    required this.endTime,
    required this.matchType,
    required this.round,
    required this.status,
    this.score,
    this.events = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLive => status == MatchStatus.live;
  bool get isCompleted => status == MatchStatus.completed;

  SportsMatch copyWith({
    MatchStatus? status,
    MatchScore? score,
    List<MatchEvent>? events,
  }) {
    return SportsMatch(
      id: id,
      tournamentId: tournamentId,
      tournamentName: tournamentName,
      sportId: sportId,
      sportName: sportName,
      teamAId: teamAId,
      teamAName: teamAName,
      teamALogo: teamALogo,
      teamBId: teamBId,
      teamBName: teamBName,
      teamBLogo: teamBLogo,
      venueId: venueId,
      venueName: venueName,
      venueAddress: venueAddress,
      latitude: latitude,
      longitude: longitude,
      scheduledDate: scheduledDate,
      startTime: startTime,
      endTime: endTime,
      matchType: matchType,
      round: round,
      status: status ?? this.status,
      score: score ?? this.score,
      events: events ?? this.events,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
