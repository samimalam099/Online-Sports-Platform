import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_speech_to_text_repository.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_text_to_speech_repository.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/voice_assistant_service.dart';

void main() {
  group('Voice & Text-To-Speech Repository Tests', () {
    test('MockSpeechToTextRepository handles listening stream and lifecycle',
        () async {
      final sttRepo = MockSpeechToTextRepository();
      expect(await sttRepo.isAvailable(), isTrue);

      final perm = await sttRepo.requestPermission();
      expect(perm, equals(VoicePermissionState.granted));

      final stream = sttRepo.startListening();
      expect(sttRepo.currentState, equals(VoiceState.listening));

      final text = await stream.first;
      expect(text, contains('Find cricket'));

      await sttRepo.stopListening();
      expect(sttRepo.currentState, equals(VoiceState.idle));
    });

    test('MockTextToSpeechRepository handles speak and stop', () async {
      final ttsRepo = MockTextToSpeechRepository();
      expect(ttsRepo.isSpeaking, isFalse);

      await ttsRepo.speak('Hello sports fan!');
      expect(ttsRepo.isSpeaking, isTrue);

      await ttsRepo.stop();
      expect(ttsRepo.isSpeaking, isFalse);
    });
  });
}
