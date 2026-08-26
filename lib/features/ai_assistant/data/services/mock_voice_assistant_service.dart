import '../../domain/services/voice_assistant_service.dart';

class MockVoiceAssistantService implements VoiceAssistantService {
  VoiceState _state = VoiceState.idle;

  @override
  VoiceState get state => _state;

  @override
  Future<void> startListening({
    required Function(String text) onTranscript,
    required Function(String error) onError,
  }) async {
    _state = VoiceState.listening;
    await Future.delayed(const Duration(milliseconds: 500));
    _state = VoiceState.processing;
    onTranscript('Find badminton courts in Jaipur under 500');
  }

  @override
  Future<void> stopListening() async {
    _state = VoiceState.idle;
  }

  @override
  Future<String> speechToText(List<int> audioBytes) async {
    return 'Find badminton courts in Jaipur under 500';
  }

  @override
  Future<void> textToSpeech(String text) async {
    _state = VoiceState.speaking;
    await Future.delayed(const Duration(milliseconds: 500));
    _state = VoiceState.idle;
  }
}
