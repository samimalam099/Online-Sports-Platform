import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/data/repositories/video_analysis_repository_impl.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_pose_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_video_ai_analysis_service.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('VideoAnalysisRepository Pipeline & Deletion Tests', () {
    late VideoAnalysisRepositoryImpl repository;
    late VideoAnalysisLocalDataSource dataSource;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
      final poseService = MockPoseAnalysisService();
      final aiService = MockVideoAiAnalysisService();
      repository = VideoAnalysisRepositoryImpl(
        dataSource: dataSource,
        poseService: poseService,
        aiService: aiService,
      );
    });

    test('createSession and startAnalysis runs asynchronous job to completion',
        () async {
      final session = await repository.createSession(
        userId: 'usr_1',
        sportId: 'cricket',
        analysisType: 'batting_technique',
        videoId: 'v_1',
      );

      expect(session.status, equals(SessionStatus.draft));

      final job = await repository.startAnalysis(session.id);
      expect(job.sessionId, equals(session.id));

      final finalJob = await repository.getAnalysisStatus(job.id).last;
      expect(finalJob.status, equals(JobStatus.completed));
      expect(finalJob.progress, equals(1.0));

      final report = await repository.getAnalysisResult(session.id);
      expect(report.sessionId, equals(session.id));
    });

    test('deleteAnalysis purges session, job, and report data', () async {
      final session = await repository.createSession(
        userId: 'usr_2',
        sportId: 'tennis',
        analysisType: 'serve',
        videoId: 'v_2',
      );
      final job = await repository.startAnalysis(session.id);
      await repository.getAnalysisStatus(job.id).last;

      await repository.deleteAnalysis(session.id);
      final history = await repository.getHistory(userId: 'usr_2');
      expect(history.any((s) => s.id == session.id), isFalse);
    });
  });
}
