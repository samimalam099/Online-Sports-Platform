class MatchEvent {
  final String id;
  final String matchId;
  final DateTime timestamp;
  final String type; // goal, yellowCard, wicket, boundary, substitution
  final String participantId;
  final Map<String, dynamic> metadata;

  const MatchEvent({
    required this.id,
    required this.matchId,
    required this.timestamp,
    required this.type,
    required this.participantId,
    this.metadata = const {},
  });
}
