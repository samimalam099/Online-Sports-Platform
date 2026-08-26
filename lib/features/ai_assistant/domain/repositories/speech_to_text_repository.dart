import '../entities/ai_enums.dart';

abstract class SpeechToTextRepository {
  Future<bool> isAvailable();

  Future<VoicePermissionState> checkPermission();

  Future<VoicePermissionState> requestPermission();

  Stream<String> startListening();

  Future<void> stopListening();

  Future<void> cancelListening();

  VoiceState get currentState;
}
