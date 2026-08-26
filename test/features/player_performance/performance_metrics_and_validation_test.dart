import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/player_performance/data/datasources/player_performance_local_data_source.dart';
import 'package:sports_platform/features/player_performance/domain/entities/performance_metric.dart';

void main() {
  group('Performance Metric Validation Tests', () {
    late PlayerPerformanceLocalDataSource dataSource;

    setUp(() {
      dataSource = PlayerPerformanceLocalDataSource();
    });

    test('getMetrics verifies source, confidence, and reviewStatus', () async {
      final metrics = await dataSource.getMetrics('usr_101');

      expect(metrics.isNotEmpty, isTrue);
      final smashMetric =
          metrics.firstWhere((m) => m.skillName == 'Smash Speed');
      expect(smashMetric.source, equals(MetricSource.videoAnalysis));
      expect(smashMetric.confidence, equals(0.94));
      expect(smashMetric.reviewStatus, equals(MetricReviewStatus.verified));
      expect(smashMetric.isVerified, isTrue);
    });
  });
}
