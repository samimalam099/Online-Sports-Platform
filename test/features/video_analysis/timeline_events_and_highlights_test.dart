import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_event.dart';
import 'package:sports_platform/features/video_analysis/domain/entities/video_highlight.dart';

void main() {
  group('Timeline Events & Highlights Navigation Tests', () {
    test('VideoEvent formats timestamp correctly as mm:ss', () {
      const event = VideoEvent(
        id: 'evt_1',
        videoId: 'vid_101',
        timestamp: Duration(seconds: 125), // 2 min 5 sec
        type: 'shot',
        confidence: 0.95,
      );

      expect(event.formattedTimestamp, equals('02:05'));
    });

    test('VideoHighlight calculates clip duration and formatted range', () {
      const highlight = VideoHighlight(
        id: 'hl_1',
        videoId: 'vid_101',
        startTime: Duration(seconds: 10),
        endTime: Duration(seconds: 18),
        eventType: 'shot',
        label: 'Best Cover Drive',
      );

      expect(highlight.duration.inSeconds, equals(8));
      expect(highlight.formattedRange, equals('0:10 - 0:18'));
    });
  });
}
