enum VoiceState {
  idle,
  listening,
  processing,
  speaking,
  error,
}

abstract class VoiceAssistantService {
  VoiceState get state;

  Future<void> startListening({
    required Function(String text) onTranscript,
    required Function(String error) onError,
  });

  Future<void> stopListening();

  Future<String> speechToText(List<int> audioBytes);

  Future<void> textToSpeech(String text);
}
