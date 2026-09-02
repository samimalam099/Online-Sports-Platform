import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/performance_snapshot.dart';

void main() {
  group('Performance Snapshots & Trend Analysis Tests', () {
    late VideoAnalysisLocalDataSource dataSource;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
    });

    test('getSnapshots retrieves historical metrics for player', () async {
      final snapshots =
          await dataSource.getSnapshots('player_1', sportId: 'cricket');
      expect(snapshots.length, greaterThanOrEqualTo(3));

      final firstVal = snapshots.first.value;
      final lastVal = snapshots.last.value;
      expect(lastVal, greaterThan(firstVal)); // Demonstrating improvement trend
    });

    test('saveSnapshot stores new historical metric snapshot', () async {
      final snapshot = PerformanceSnapshot(
        id: 'snap_new',
        playerId: 'player_1',
        sportId: 'cricket',
        metric: 'Follow-through (Estimated from video)',
        value: 92.0,
        sourceVideoId: 'vid_101',
        createdAt: DateTime.now(),
      );

      final saved = await dataSource.saveSnapshot(snapshot);
      expect(saved.id, equals('snap_new'));
      expect(saved.value, equals(92.0));
    });
  });
}
