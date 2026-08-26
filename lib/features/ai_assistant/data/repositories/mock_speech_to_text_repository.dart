import 'dart:async';
import '../../domain/entities/ai_enums.dart';
import '../../domain/repositories/speech_to_text_repository.dart';

class MockSpeechToTextRepository implements SpeechToTextRepository {
  VoiceState _state = VoiceState.idle;
  VoicePermissionState _permission = VoicePermissionState.granted;
  StreamController<String>? _speechController;

  @override
  VoiceState get currentState => _state;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<VoicePermissionState> checkPermission() async => _permission;

  @override
  Future<VoicePermissionState> requestPermission() async {
    _permission = VoicePermissionState.granted;
    return _permission;
  }

  @override
  Stream<String> startListening() {
    _state = VoiceState.listening;
    _speechController = StreamController<String>.broadcast();

    // Emit simulated recognized speech chunks
    Timer(const Duration(milliseconds: 600), () {
      if (_state == VoiceState.listening) {
        _speechController?.add('Find cricket');
      }
    });
    Timer(const Duration(milliseconds: 1400), () {
      if (_state == VoiceState.listening) {
        _speechController?.add('Find cricket academies near me');
      }
    });

    return _speechController!.stream;
  }

  @override
  Future<void> stopListening() async {
    _state = VoiceState.processing;
    await _speechController?.close();
    _speechController = null;
    _state = VoiceState.idle;
  }

  @override
  Future<void> cancelListening() async {
    _state = VoiceState.idle;
    await _speechController?.close();
    _speechController = null;
  }
}
