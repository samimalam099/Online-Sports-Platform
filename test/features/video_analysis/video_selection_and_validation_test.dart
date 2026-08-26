import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/repositories/sports_analysis_rule_repository_impl.dart';

void main() {
  group('Video Selection & Multi-Sport Validation Tests', () {
    late SportsAnalysisRuleRepositoryImpl ruleRepo;

    setUp(() {
      ruleRepo = SportsAnalysisRuleRepositoryImpl();
    });

    test('getAllConfigurations returns supported sports configurations',
        () async {
      final configs = await ruleRepo.getAllConfigurations();
      expect(configs.isNotEmpty, isTrue);
      expect(configs.any((c) => c.sportId == 'cricket'), isTrue);
      expect(configs.any((c) => c.sportId == 'football'), isTrue);
      expect(configs.any((c) => c.sportId == 'tennis'), isTrue);
      expect(configs.any((c) => c.sportId == 'badminton'), isTrue);
      expect(configs.any((c) => c.sportId == 'basketball'), isTrue);
    });

    test(
        'getAvailableAnalysisTypes returns sport-specific analysis types for Cricket',
        () async {
      final types = await ruleRepo.getAvailableAnalysisTypes('cricket');
      expect(types.any((t) => t.id == 'batting_technique'), isTrue);
      expect(types.any((t) => t.id == 'bowling_action'), isTrue);
    });

    test(
        'getAvailableAnalysisTypes returns sport-specific analysis types for Tennis',
        () async {
      final types = await ruleRepo.getAvailableAnalysisTypes('tennis');
      expect(types.any((t) => t.id == 'serve'), isTrue);
      expect(types.any((t) => t.id == 'forehand'), isTrue);
    });

    test('fallback configuration provided for future unlisted sports',
        () async {
      final cfg = await ruleRepo.getConfigurationForSport('rugby');
      expect(cfg, isNotNull);
      expect(cfg!.sportId, equals('rugby'));
      expect(cfg.analysisTypes.isNotEmpty, isTrue);
    });
  });
}
