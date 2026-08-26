import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/data/repositories/video_analysis_repository_impl.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_pose_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_video_ai_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('Privacy Sharing & Coach Review Request Tests', () {
    late VideoAnalysisRepositoryImpl repository;

    setUp(() {
      final dataSource = VideoAnalysisLocalDataSource();
      final poseService = MockPoseAnalysisService();
      final aiService = MockVideoAiAnalysisService();
      repository = VideoAnalysisRepositoryImpl(
        dataSource: dataSource,
        poseService: poseService,
        aiService: aiService,
      );
    });

    test('shareAnalysis creates secure link with configured privacy level',
        () async {
      final share = await repository.shareAnalysis(
        sessionId: 'sess_100',
        privacyLevel: PrivacyLevel.shareableLink,
      );

      expect(share.videoAnalysisId, equals('sess_100'));
      expect(share.privacyLevel, equals(PrivacyLevel.shareableLink));
      expect(share.shareUrl, contains('https://sportsplatform.com/v/sess_100'));
    });

    test('requestCoachReview creates review request for coach', () async {
      final review = await repository.requestCoachReview(
        sessionId: 'sess_100',
        coachId: 'coach_1',
        coachName: 'Coach Alex',
        comment: 'Please check my racket drop angle.',
      );

      expect(review.videoAnalysisId, equals('sess_100'));
      expect(review.coachId, equals('coach_1'));
      expect(review.status, equals(CoachReviewStatus.requested));
    });
  });
}
