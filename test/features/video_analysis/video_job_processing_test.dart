import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_job.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('Asynchronous Job Queue & Progress Tracking Tests', () {
    late VideoAnalysisLocalDataSource dataSource;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
    });

    test('createJob registers new job in queued status with initial progress',
        () async {
      final job = VideoAnalysisJob(
        id: 'job_1',
        videoId: 'vid_101',
        playerId: 'player_1',
        sportId: 'cricket',
        status: JobStatus.queued,
        progress: 0.0,
        createdAt: DateTime.now(),
      );

      final created = await dataSource.createJob(job);
      expect(created.id, equals('job_1'));
      expect(created.status, equals(JobStatus.queued));
      expect(created.isProcessing, isTrue);
    });

    test(
        'updateJobProgress updates job status, progress percentage and sets completedAt on finish',
        () async {
      final job = VideoAnalysisJob(
        id: 'job_2',
        videoId: 'vid_102',
        playerId: 'player_1',
        sportId: 'football',
        status: JobStatus.processing,
        progress: 45.0,
        createdAt: DateTime.now(),
      );
      await dataSource.createJob(job);

      final updated = await dataSource.updateJobProgress(
          'job_2', JobStatus.completed, 100.0);
      expect(updated.status, equals(JobStatus.completed));
      expect(updated.progress, equals(100.0));
      expect(updated.isCompleted, isTrue);
      expect(updated.completedAt, isNotNull);
    });
  });
}
