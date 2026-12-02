import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class DhikrTtsService {
  DhikrTtsService._() {
    _tts.setCompletionHandler(() {
      speakingId.value = null;
    });
    _tts.setCancelHandler(() {
      speakingId.value = null;
    });
    _tts.setErrorHandler((_) {
      speakingId.value = null;
    });
  }

  static final DhikrTtsService instance = DhikrTtsService._();

  final FlutterTts _tts = FlutterTts();
  final ValueNotifier<String?> speakingId = ValueNotifier<String?>(null);

  Future<void> toggleSpeak({
    required String id,
    required String text,
    String languageCode = 'ar-SA',
  }) async {
    if (speakingId.value == id) {
      await stop();
      return;
    }

    try {
      await _tts.stop();
      await _tts.setLanguage(languageCode);
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      speakingId.value = id;
      await _tts.speak(text);
    } catch (_) {
      speakingId.value = null;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    speakingId.value = null;
  }
}
