import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/player_performance/data/datasources/player_performance_local_data_source.dart';
import 'package:sports_platform/features/player_performance/domain/entities/player_goal.dart';
import 'package:sports_platform/features/player_performance/domain/entities/training_session.dart';

void main() {
  group('Player Goals & Training History Tests', () {
    late PlayerPerformanceLocalDataSource dataSource;

    setUp(() {
      dataSource = PlayerPerformanceLocalDataSource();
    });

    test(
        'getGoals returns active performance goals and calculates progress percentage',
        () async {
      final goals = await dataSource.getGoals('usr_101');

      expect(goals.isNotEmpty, isTrue);
      final goal = goals.first;
      expect(goal.status, equals(GoalStatus.active));
      expect(goal.progressPercentage, greaterThan(90.0));
    });

    test('getTrainingHistory returns session logs with notes and duration',
        () async {
      final history = await dataSource.getTrainingHistory('usr_101');

      expect(history.isNotEmpty, isTrue);
      final session = history.first;
      expect(session.type, equals(TrainingType.academy));
      expect(session.durationMinutes, equals(90));
      expect(session.notes, contains('footwork recovery'));
    });
  });
}
