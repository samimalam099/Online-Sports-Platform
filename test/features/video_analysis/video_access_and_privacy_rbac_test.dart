import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/datasources/video_analysis_local_data_source.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_access.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_analysis_enums.dart';

void main() {
  group('Video Access Control & RBAC Tests', () {
    late VideoAnalysisLocalDataSource dataSource;

    setUp(() {
      dataSource = VideoAnalysisLocalDataSource();
    });

    test('owner has access to private video by default', () async {
      final hasAccess = await dataSource.hasAccess('vid_101', 'player_1');
      expect(hasAccess, isTrue);
    });

    test('unauthorized user cannot access private video', () async {
      final hasAccess = await dataSource.hasAccess('vid_101', 'random_user');
      expect(hasAccess, isFalse);
    });

    test('grantAccess enables coach access and revokeAccess removes it',
        () async {
      final access = VideoAccess(
        id: 'acc_test',
        videoId: 'vid_101',
        userId: 'coach_2',
        role: VideoAccessRole.coach,
      );
      await dataSource.grantAccess(access);

      final hasAccessBefore = await dataSource.hasAccess('vid_101', 'coach_2');
      expect(hasAccessBefore, isTrue);

      final revoked = await dataSource.revokeAccess('vid_101', 'coach_2');
      expect(revoked, isTrue);

      final hasAccessAfter = await dataSource.hasAccess('vid_101', 'coach_2');
      expect(hasAccessAfter, isFalse);
    });

    test(
        'deleteVideo marks video status as deleted so it is not returned in lists',
        () async {
      final deleted = await dataSource.deleteVideo('vid_101');
      expect(deleted, isTrue);

      final video = await dataSource.getVideo('vid_101');
      expect(video, isNull);
    });
  });
}
