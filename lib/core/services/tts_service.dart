import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Read-aloud for the oral test: the real interview is spoken, so every
/// question and its official answers can be listened to.
class TtsService {
  TtsService() {
    _ignoreMissing(_tts.setLanguage('en-US'));
    _ignoreMissing(_tts.setSpeechRate(0.45));
    _ignoreMissing(_tts.setPitch(1.0));
  }

  // Desktop/test platforms have no TTS engine; read-aloud just no-ops there.
  void _ignoreMissing(Future<dynamic> f) {
    f.catchError((Object e) {
      if (e is! MissingPluginException) throw e;
    });
  }

  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  bool get speaking => _speaking;

  Future<void> setRate(double rate) async =>
      _ignoreMissing(_tts.setSpeechRate(rate));

  Future<void> speak(
    String text, {
    String lang = 'en',
    void Function()? onDone,
  }) async {
    try {
      await _tts.stop();
      _ignoreMissing(_tts.setLanguage(lang == 'fr' ? 'fr-CA' : 'en-CA'));
      _speaking = true;
      _tts.setCompletionHandler(() {
        _speaking = false;
        onDone?.call();
      });
      _tts.setCancelHandler(() {
        _speaking = false;
      });
      await _tts.speak(text);
    } on MissingPluginException {
      // No TTS engine on this platform; read-aloud just no-ops.
      _speaking = false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } on MissingPluginException {
      // No engine on this platform.
    }
    _speaking = false;
  }
}

final ttsProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  ref.onDispose(tts.stop);
  return tts;
});
