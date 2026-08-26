enum MetricSource {
  manual,
  coach,
  videoAnalysis,
  match,
  training,
}

enum MetricReviewStatus {
  pending,
  verified,
  rejected,
}

class PerformanceMetric {
  final String id;
  final String playerId;
  final String sportId;
  final String skillId;
  final String skillName;
  final double value;
  final String unit;
  final MetricSource source;
  final DateTime recordedAt;
  final double? confidence;
  final DateTime? generatedAt;
  final MetricReviewStatus reviewStatus;

  const PerformanceMetric({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.skillId,
    required this.skillName,
    required this.value,
    required this.unit,
    required this.source,
    required this.recordedAt,
    this.confidence,
    this.generatedAt,
    this.reviewStatus = MetricReviewStatus.verified,
  });

  bool get isVerified => reviewStatus == MetricReviewStatus.verified;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'sportId': sportId,
      'skillId': skillId,
      'skillName': skillName,
      'value': value,
      'unit': unit,
      'source': source.name,
      'recordedAt': recordedAt.toIso8601String(),
      'confidence': confidence,
      'generatedAt': generatedAt?.toIso8601String(),
      'reviewStatus': reviewStatus.name,
    };
  }

  factory PerformanceMetric.fromJson(Map<String, dynamic> json) {
    return PerformanceMetric(
      id: json['id'] as String? ?? '',
      playerId: json['playerId'] as String? ?? '',
      sportId: json['sportId'] as String? ?? '',
      skillId: json['skillId'] as String? ?? '',
      skillName: json['skillName'] as String? ?? 'General Skill',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '%',
      source: MetricSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => MetricSource.manual,
      ),
      recordedAt: json['recordedAt'] != null
          ? DateTime.parse(json['recordedAt'] as String)
          : DateTime.now(),
      confidence: (json['confidence'] as num?)?.toDouble(),
      generatedAt: json['generatedAt'] != null
          ? DateTime.parse(json['generatedAt'] as String)
          : null,
      reviewStatus: MetricReviewStatus.values.firstWhere(
        (e) => e.name == json['reviewStatus'],
        orElse: () => MetricReviewStatus.verified,
      ),
    );
  }
}
