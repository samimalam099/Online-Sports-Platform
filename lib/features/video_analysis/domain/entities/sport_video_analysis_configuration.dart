class AnalysisTypeInfo {
  final String id;
  final String name;
  final String description;
  final String iconName;

  const AnalysisTypeInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
  });
}

class SportVideoAnalysisConfiguration {
  final String sportId;
  final String sportName;
  final List<AnalysisTypeInfo> analysisTypes;
  final List<String> metrics;
  final List<String> keypoints;
  final List<String> rules;
  final List<String> recommendationCategories;

  const SportVideoAnalysisConfiguration({
    required this.sportId,
    required this.sportName,
    required this.analysisTypes,
    required this.metrics,
    required this.keypoints,
    required this.rules,
    required this.recommendationCategories,
  });
}
