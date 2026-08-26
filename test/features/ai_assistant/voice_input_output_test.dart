import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/services/text_to_speech_service.dart';
import 'package:sports_platform/features/ai_assistant/data/services/voice_input_service.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/voice_assistant_service.dart';

void main() {
  group('Voice Input & Output Services Tests', () {
    late VoiceInputService voiceService;
    late TextToSpeechService ttsService;

    setUp(() {
      voiceService = VoiceInputService();
      ttsService = TextToSpeechService();
    });

    test('VoiceInputService transcribes voice queries cleanly', () async {
      expect(voiceService.state, equals(VoiceState.idle));
      expect(await voiceService.isAvailable(), isTrue);

      String recognizedText = '';
      await voiceService.startListening(
        onResult: (text) => recognizedText = text,
        onError: (err) {},
      );

      expect(recognizedText, contains('Find badminton academy'));
    });

    test('TextToSpeechService toggles speech synthesis', () async {
      ttsService.isEnabled = false;
      await ttsService.speak('Hello world');
      expect(ttsService.isSpeaking, isFalse);

      ttsService.isEnabled = true;
      final speakFuture = ttsService.speak('Hello world');
      expect(ttsService.isSpeaking, isTrue);
      await speakFuture;
      expect(ttsService.isSpeaking, isFalse);
    });
  });
}
