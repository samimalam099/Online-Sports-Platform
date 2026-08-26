import 'video_analysis_enums.dart';

class PerformanceMetric {
  final String id;
  final String sessionId;
  final String name;
  final double value;
  final String unit; // e.g. "deg", "m/s", "%", "ms"
  final String category; // e.g. "Balance", "Speed", "Alignment"
  final double confidence; // 0.0 to 1.0
  final ConfidenceLevel confidenceLevel;
  final String interpretation; // e.g. "Optimal head alignment maintained"

  const PerformanceMetric({
    required this.id,
    required this.sessionId,
    required this.name,
    required this.value,
    required this.unit,
    required this.category,
    required this.confidence,
    required this.confidenceLevel,
    required this.interpretation,
  });
}
