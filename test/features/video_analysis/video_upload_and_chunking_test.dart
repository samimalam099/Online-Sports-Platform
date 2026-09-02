import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_video_upload_service.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/player_video.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('Resumable Video Upload & Integrity Tests', () {
    late VideoAnalysisLocalDataSource dataSource;
    late MockVideoUploadService service;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
      service = MockVideoUploadService(dataSource);
    });

    test('prepareUpload creates valid upload session ID', () async {
      final sessionId = await service.prepareUpload(
        ownerId: 'player_1',
        fileName: 'swing.mp4',
        fileSize: 10485760,
        mimeType: 'video/mp4',
      );

      expect(sessionId, startsWith('up_'));
    });

    test('uploadChunk appends data chunks and completes upload successfully',
        () async {
      final sessionId = await service.prepareUpload(
        ownerId: 'player_1',
        fileName: 'kick.mp4',
        fileSize: 5242880,
        mimeType: 'video/mp4',
      );

      final chunk1 = await service.uploadChunk(
        uploadSessionId: sessionId,
        chunkIndex: 1,
        chunkData: [1, 2, 3, 4],
      );
      expect(chunk1, isTrue);

      final chunk2 = await service.uploadChunk(
        uploadSessionId: sessionId,
        chunkIndex: 2,
        chunkData: [5, 6, 7, 8],
      );
      expect(chunk2, isTrue);

      final storageRef =
          await service.completeUpload(uploadSessionId: sessionId);
      expect(storageRef, contains(sessionId));
    });

    test(
        'PlayerVideo calculates fileSizeInMB correctly and defaults to private visibility',
        () {
      final video = PlayerVideo(
        id: 'v1',
        ownerId: 'player_1',
        sportId: 'cricket',
        title: 'Cover Drive',
        description: 'Practice',
        storageReference: 'videos/v1.mp4',
        thumbnailReference: 'thumbs/v1.jpg',
        duration: const Duration(seconds: 15),
        fileSize: 15728640, // 15 MB
        status: PlayerVideoStatus.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(video.fileSizeInMB, equals(15.0));
      expect(video.visibility, equals(VideoVisibility.private));
      expect(video.isPrivate, isTrue);
    });
  });
}
