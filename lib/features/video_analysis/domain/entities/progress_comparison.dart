import 'video_analysis_session.dart';

enum MetricTrendDirection {
  improving,
  stable,
  declining,
  insufficientData,
}

class MetricTrend {
  final String metricName;
  final MetricTrendDirection direction;
  final String changeDescription;
  final List<double> historicalValues;

  const MetricTrend({
    required this.metricName,
    required this.direction,
    required this.changeDescription,
    required this.historicalValues,
  });
}

class ProgressComparison {
  final String sportId;
  final String analysisType;
  final List<VideoAnalysisSession> sessions;
  final List<MetricTrend> metricTrends;
  final MetricTrendDirection overallTrend;
  final String summary;

  const ProgressComparison({
    required this.sportId,
    required this.analysisType,
    required this.sessions,
    required this.metricTrends,
    required this.overallTrend,
    required this.summary,
  });
}
