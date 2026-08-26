import 'performance_metric.dart';
import 'performance_score.dart';
import 'video_analysis_enums.dart';

class VideoAnalysisReport {
  final String id;
  final String sessionId;
  final String sportId;
  final String sportName;
  final String analysisType;
  final String summary;
  final List<String> keyObservations;
  final List<PerformanceMetric> metrics;
  final List<String> strengths;
  final List<String> areasToImprove;
  final List<String> recommendedDrills;
  final PerformanceScore? overallScore;
  final ConfidenceLevel confidenceLevel;
  final String videoQualityMessage;
  final bool isReliable;
  final DateTime createdAt;

  const VideoAnalysisReport({
    required this.id,
    required this.sessionId,
    required this.sportId,
    required this.sportName,
    required this.analysisType,
    required this.summary,
    required this.keyObservations,
    required this.metrics,
    required this.strengths,
    required this.areasToImprove,
    required this.recommendedDrills,
    this.overallScore,
    required this.confidenceLevel,
    required this.videoQualityMessage,
    required this.isReliable,
    required this.createdAt,
  });
}
