class MatchEvent {
  final String id;
  final String matchId;
  final DateTime timestamp;
  final String eventType;
  final String teamId;
  final String playerId;
  final String playerName;
  final Map<String, dynamic> metadata;

  const MatchEvent({
    required this.id,
    required this.matchId,
    required this.timestamp,
    required this.eventType,
    required this.teamId,
    required this.playerId,
    required this.playerName,
    this.metadata = const {},
  });
}
