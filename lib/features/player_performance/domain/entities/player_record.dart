class PlayerRecord {
  final String id;
  final String playerId;
  final String sportId;
  final String metric;
  final double value;
  final String unit;
  final DateTime achievedAt;
  final String source; // e.g. "Tournament Match", "Coach Assessment"

  const PlayerRecord({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.metric,
    required this.value,
    required this.unit,
    required this.achievedAt,
    required this.source,
  });
}
