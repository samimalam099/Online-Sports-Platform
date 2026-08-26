class TextToSpeechService {
  bool isEnabled = true;
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  Future<void> speak(String text) async {
    if (!isEnabled || text.trim().isEmpty) return;
    _isSpeaking = true;
    await Future.delayed(const Duration(milliseconds: 300));
    _isSpeaking = false;
  }

  Future<void> stop() async {
    _isSpeaking = false;
  }

  Future<void> pause() async {
    _isSpeaking = false;
  }

  Future<void> resume() async {}
}
