class PerformanceSnapshot {
  final String id;
  final String playerId;
  final String sportId;
  final String metric;
  final double value;
  final String sourceVideoId;
  final DateTime createdAt;

  const PerformanceSnapshot({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.metric,
    required this.value,
    required this.sourceVideoId,
    required this.createdAt,
  });
}
