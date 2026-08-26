import '../entities/sport_video_analysis_configuration.dart';

abstract class SportsAnalysisRuleRepository {
  Future<List<SportVideoAnalysisConfiguration>> getAllConfigurations();
  Future<SportVideoAnalysisConfiguration?> getConfigurationForSport(
      String sportId);
  Future<List<AnalysisTypeInfo>> getAvailableAnalysisTypes(String sportId);
  Future<List<String>> getRulesForAnalysisType({
    required String sportId,
    required String analysisType,
  });
}
