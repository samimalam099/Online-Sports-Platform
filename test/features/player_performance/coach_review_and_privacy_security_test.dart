import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/player_performance/data/datasources/player_performance_local_data_source.dart';
import 'package:sports_platform/features/player_performance/domain/entities/video_analysis_intelligence.dart';

void main() {
  group('Coach Video Review & Privacy Security Tests', () {
    late PlayerPerformanceLocalDataSource dataSource;

    setUp(() {
      dataSource = PlayerPerformanceLocalDataSource();
    });

    test(
        'getAnalysisForVideo enforces VideoPrivacyLevel defaults and returns key moments',
        () async {
      final analysis = await dataSource.getAnalysisForVideo('vid_101');

      expect(analysis, isNotNull);
      expect(analysis!.privacy, equals(VideoPrivacyLevel.sharedWithCoach));
      expect(analysis.moments.length, equals(2));
      expect(analysis.moments.first.title, equals('Jump Preparation'));
    });

    test('addCoachReview appends authorized coach feedback to video analysis',
        () async {
      final review = await dataSource.addCoachReview(
        analysisId: 'an_101',
        coachId: 'coach_2',
        coachName: 'Coach Suresh',
        comment: 'Focus on balance on follow-through.',
      );

      expect(review.coachId, equals('coach_2'));
      final updatedAnalysis = await dataSource.getAnalysisForVideo('vid_101');
      expect(updatedAnalysis!.coachReviews.any((r) => r.coachId == 'coach_2'),
          isTrue);
    });
  });
}
