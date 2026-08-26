import '../entities/movement_sequence.dart';
import '../entities/performance_metric.dart';
import '../entities/video_analysis_report.dart';

abstract class VideoAiAnalysisService {
  Future<VideoAnalysisReport> analyze({
    required String sessionId,
    required String sportId,
    required String analysisType,
    required List<MovementSequence> movements,
    required List<PerformanceMetric> cvMetrics,
  });

  List<String> generateInsights({
    required String sportId,
    required String analysisType,
    required List<PerformanceMetric> metrics,
  });

  List<String> generateRecommendations({
    required String sportId,
    required String analysisType,
    required List<PerformanceMetric> metrics,
  });
}
