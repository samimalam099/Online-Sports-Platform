import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/data/repositories/video_analysis_repository_impl.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_pose_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_video_ai_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/progress_comparison.dart';

void main() {
  group('Progress Comparison Tests', () {
    late VideoAnalysisRepositoryImpl repository;

    setUp(() {
      final dataSource = VideoAnalysisLocalDataSource();
      final poseService = MockPoseAnalysisService();
      final aiService = MockVideoAiAnalysisService();
      repository = VideoAnalysisRepositoryImpl(
        dataSource: dataSource,
        poseService: poseService,
        aiService: aiService,
      );
    });

    test('getProgressComparison calculates metric trends across sessions',
        () async {
      final comparison = await repository.getProgressComparison(
        userId: 'current_user',
        sportId: 'tennis',
        analysisType: 'serve',
      );

      expect(comparison.sportId, equals('tennis'));
      expect(comparison.analysisType, equals('serve'));
      expect(comparison.metricTrends.isNotEmpty, isTrue);
      expect(comparison.overallTrend, equals(MetricTrendDirection.improving));
    });
  });
}
