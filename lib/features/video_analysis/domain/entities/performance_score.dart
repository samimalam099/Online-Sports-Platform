import 'video_analysis_enums.dart';

class PerformanceScore {
  final double value;
  final double scale; // e.g. 100.0
  final String category;
  final double confidence;
  final ConfidenceLevel confidenceLevel;

  const PerformanceScore({
    required this.value,
    this.scale = 100.0,
    required this.category,
    required this.confidence,
    required this.confidenceLevel,
  });

  String get formatted =>
      '${value.toStringAsFixed(0)}/${scale.toStringAsFixed(0)}';
}
