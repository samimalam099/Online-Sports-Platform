import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/player_performance/data/repositories/mock_video_storage_repository.dart';

void main() {
  group('VideoStorageRepository & Signed URLs Tests', () {
    late MockVideoStorageRepository storageRepo;

    setUp(() {
      storageRepo = MockVideoStorageRepository();
    });

    test('createUploadSession generates signed upload URL and session ID',
        () async {
      final session = await storageRepo.createUploadSession(
        playerId: 'usr_101',
        fileName: 'smash_test.mp4',
        fileSizeBytes: 10485760,
      );

      expect(session['sessionId'], contains('sess_upl_'));
      expect(session['signedUrl'], contains('signature='));
    });

    test('uploadVideo streams upload progress to 1.0', () async {
      final stream = storageRepo.uploadVideo(
        sessionId: 'sess_1',
        filePath: 'local/path/video.mp4',
      );

      final progressList = await stream.toList();
      expect(progressList.last, equals(1.0));
    });
  });
}
