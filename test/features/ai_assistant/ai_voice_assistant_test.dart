import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/services/mock_voice_assistant_service.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/voice_assistant_service.dart';

void main() {
  group('Voice AI Assistant STT & TTS Tests', () {
    late MockVoiceAssistantService voiceService;

    setUp(() {
      voiceService = MockVoiceAssistantService();
    });

    test('startListening triggers transcript callback and state transitions',
        () async {
      String? transcriptResult;

      await voiceService.startListening(
        onTranscript: (t) => transcriptResult = t,
        onError: (e) {},
      );

      expect(transcriptResult,
          equals('Find badminton courts in Jaipur under 500'));
    });

    test('textToSpeech synthesizes response audio state', () async {
      await voiceService.textToSpeech('Your booking is confirmed');
      expect(voiceService.state, equals(VoiceState.idle));
    });
  });
}
