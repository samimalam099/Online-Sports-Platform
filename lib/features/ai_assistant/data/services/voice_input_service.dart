import 'dart:async';
import '../../domain/entities/ai_enums.dart';

abstract class SpeechToTextProvider {
  Future<bool> isAvailable();
  Future<void> startListening({
    required Function(String text) onResult,
    required Function(String error) onError,
  });
  Future<void> stopListening();
  Future<void> cancelListening();
}

class MockSpeechToTextProvider implements SpeechToTextProvider {
  bool _isListening = false;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> startListening({
    required Function(String text) onResult,
    required Function(String error) onError,
  }) async {
    _isListening = true;
    // Simulate speech-to-text recognition
    await Future.delayed(const Duration(milliseconds: 600));
    if (_isListening) {
      onResult('Find badminton academy near me under 2000 rupees');
    }
  }

  @override
  Future<void> stopListening() async {
    _isListening = false;
  }

  @override
  Future<void> cancelListening() async {
    _isListening = false;
  }
}

class VoiceInputService {
  final SpeechToTextProvider _sttProvider;
  VoiceState _state = VoiceState.idle;

  VoiceInputService({SpeechToTextProvider? sttProvider})
      : _sttProvider = sttProvider ?? MockSpeechToTextProvider();

  VoiceState get state => _state;

  Future<bool> isAvailable() => _sttProvider.isAvailable();

  Future<void> startListening({
    required Function(String text) onResult,
    required Function(String error) onError,
  }) async {
    _state = VoiceState.listening;
    try {
      await _sttProvider.startListening(
        onResult: (text) {
          _state = VoiceState.processing;
          onResult(text);
          _state = VoiceState.idle;
        },
        onError: (err) {
          _state = VoiceState.error;
          onError(err);
        },
      );
    } catch (e) {
      _state = VoiceState.error;
      onError(e.toString());
    }
  }

  Future<void> stopListening() async {
    await _sttProvider.stopListening();
    _state = VoiceState.idle;
  }

  Future<void> cancelListening() async {
    await _sttProvider.cancelListening();
    _state = VoiceState.idle;
  }
}
