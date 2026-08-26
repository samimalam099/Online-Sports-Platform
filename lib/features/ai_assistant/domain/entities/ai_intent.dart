import 'ai_enums.dart';

class AiIntent {
  final AiIntentType type;
  final double confidence;
  final Map<String, dynamic> extractedEntities;

  const AiIntent({
    required this.type,
    required this.confidence,
    required this.extractedEntities,
  });

  String? get sport => extractedEntities['sport'] as String?;
  String? get location => extractedEntities['location'] as String?;
  double? get maxPrice => (extractedEntities['maxPrice'] as num?)?.toDouble();
  double? get maxDistanceKm =>
      (extractedEntities['maxDistanceKm'] as num?)?.toDouble();
  int? get minExperienceYears =>
      extractedEntities['minExperienceYears'] as int?;
  double? get minRating => (extractedEntities['minRating'] as num?)?.toDouble();
  bool? get isIndoor => extractedEntities['isIndoor'] as bool?;

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'confidence': confidence,
      'extractedEntities': extractedEntities,
    };
  }

  factory AiIntent.fromJson(Map<String, dynamic> json) {
    return AiIntent(
      type: AiIntentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AiIntentType.unknownIntent,
      ),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
      extractedEntities:
          (json['extractedEntities'] as Map<String, dynamic>?) ?? {},
    );
  }
}
