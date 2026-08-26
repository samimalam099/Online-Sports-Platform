import 'dart:async';
import '../../domain/repositories/text_to_speech_repository.dart';

class MockTextToSpeechRepository implements TextToSpeechRepository {
  bool _isSpeaking = false;
  Timer? _timer;

  @override
  bool get isSpeaking => _isSpeaking;

  @override
  Future<void> speak(String text) async {
    _isSpeaking = true;
    _timer?.cancel();
    // Simulate speaking duration
    _timer = Timer(const Duration(seconds: 3), () {
      _isSpeaking = false;
    });
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _isSpeaking = false;
  }

  @override
  Future<void> pause() async {
    _isSpeaking = false;
  }

  @override
  Future<void> resume() async {
    _isSpeaking = true;
  }
}
