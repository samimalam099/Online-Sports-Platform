abstract class TextToSpeechRepository {
  Future<void> speak(String text);

  Future<void> stop();

  Future<void> pause();

  Future<void> resume();

  bool get isSpeaking;
}
