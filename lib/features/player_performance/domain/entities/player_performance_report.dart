import 'performance_metric.dart';
import 'player_goal.dart';

class PlayerPerformanceReport {
  final String id;
  final String playerId;
  final String sportId;
  final String title;
  final DateTime generatedAt;
  final String overview;
  final List<PerformanceMetric> metrics;
  final List<PlayerGoal> goals;
  final List<String> coachNotes;

  const PlayerPerformanceReport({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.title,
    required this.generatedAt,
    required this.overview,
    this.metrics = const [],
    this.goals = const [],
    this.coachNotes = const [],
  });
}
