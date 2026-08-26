import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_video_ai_analysis_service.dart';

void main() {
  group('MockVideoAiAnalysisService AI Report Generation Tests', () {
    late MockVideoAiAnalysisService aiService;

    setUp(() {
      aiService = MockVideoAiAnalysisService();
    });

    test('analyze generates comprehensive performance report for Tennis Serve',
        () async {
      final report = await aiService.analyze(
        sessionId: 'sess_1',
        sportId: 'tennis',
        analysisType: 'serve',
        movements: const [],
        cvMetrics: const [],
      );

      expect(report.sessionId, equals('sess_1'));
      expect(report.sportId, equals('tennis'));
      expect(report.keyObservations.isNotEmpty, isTrue);
      expect(report.metrics.isNotEmpty, isTrue);
      expect(report.strengths.isNotEmpty, isTrue);
      expect(report.areasToImprove.isNotEmpty, isTrue);
      expect(report.recommendedDrills.isNotEmpty, isTrue);
      expect(report.overallScore, isNotNull);
      expect(report.isReliable, isTrue);
    });
  });
}
