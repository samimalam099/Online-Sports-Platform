import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/data/repositories/mock_video_storage_repository.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('MockVideoStorageRepository Upload & Cancel Tests', () {
    late MockVideoStorageRepository storageRepo;
    late VideoAnalysisLocalDataSource dataSource;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
      storageRepo = MockVideoStorageRepository(dataSource);
    });

    test('createUploadSession returns signed upload URL and storage reference',
        () async {
      final session = await storageRepo.createUploadSession(
        userId: 'usr_1',
        fileName: 'test_serve.mp4',
        mimeType: 'video/mp4',
        sizeBytes: 12000000,
      );

      expect(session.uploadId.isNotEmpty, isTrue);
      expect(session.signedUploadUrl,
          contains('https://storage.sportsplatform.com'));
      expect(session.storageReference, contains('test_serve.mp4'));
    });

    test('uploadVideo streams progress steps to 100%', () async {
      final session = await storageRepo.createUploadSession(
        userId: 'usr_1',
        fileName: 'test_serve.mp4',
        mimeType: 'video/mp4',
        sizeBytes: 12000000,
      );

      final progressList = await storageRepo
          .uploadVideo(
            uploadSession: session,
            filePath: 'local/path/test_serve.mp4',
          )
          .toList();

      expect(progressList.last, equals(1.0));

      final asset = await storageRepo.getVideo(session.uploadId);
      expect(asset.uploadStatus, equals(UploadStatus.uploaded));
    });

    test('deleteVideo updates upload status to cancelled', () async {
      final session = await storageRepo.createUploadSession(
        userId: 'usr_1',
        fileName: 'test_serve.mp4',
        mimeType: 'video/mp4',
        sizeBytes: 12000000,
      );

      await storageRepo.deleteVideo(session.uploadId);
      final asset = await storageRepo.getVideo(session.uploadId);
      expect(asset.uploadStatus, equals(UploadStatus.cancelled));
    });
  });
}
