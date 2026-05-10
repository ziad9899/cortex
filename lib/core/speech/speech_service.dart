import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Thin wrapper around `speech_to_text`. Resolves an Arabic / English locale,
/// streams interim results to a callback, and falls back gracefully when the
/// platform refuses (no permission, no engine, simulator, etc.).
class SpeechService {
  SpeechService();

  final stt.SpeechToText _stt = stt.SpeechToText();
  bool _available = false;

  bool get isListening => _stt.isListening;
  bool get isAvailable => _available;

  /// Platform handshake. Retried every call so a user who denies the mic
  /// prompt once can grant it later without restarting the app.
  Future<bool> ensureInitialized() async {
    if (_available) return true;
    try {
      _available = await _stt.initialize(
        onError: (e) => debugPrint('speech error: ${e.errorMsg}'),
        onStatus: (s) => debugPrint('speech status: $s'),
      );
    } catch (e) {
      debugPrint('speech init failed: $e');
      _available = false;
    }
    return _available;
  }

  /// Picks the closest installed locale for the requested language.
  /// Falls back to whatever the platform reports as default.
  Future<String?> _resolveLocale(String lang) async {
    final locales = await _stt.locales();
    final wantArabic = lang != 'en';
    for (final l in locales) {
      final id = l.localeId.toLowerCase();
      if (wantArabic && (id.startsWith('ar') || id.contains('arab'))) return l.localeId;
      if (!wantArabic && (id.startsWith('en') || id.contains('engl'))) return l.localeId;
    }
    final sys = await _stt.systemLocale();
    return sys?.localeId;
  }

  /// Begins listening. [onPartial] fires on every interim chunk; [onFinal]
  /// fires once when recognition wraps. Returns true if listening actually started.
  Future<bool> start({
    required String lang,
    required void Function(String partial) onPartial,
    required void Function(String finalText) onFinal,
  }) async {
    if (!await ensureInitialized() || !_available) return false;
    if (_stt.isListening) await _stt.stop();

    final localeId = await _resolveLocale(lang);

    void handle(SpeechRecognitionResult r) {
      final t = r.recognizedWords;
      if (r.finalResult) {
        onFinal(t);
      } else {
        onPartial(t);
      }
    }

    try {
      await _stt.listen(
        onResult: handle,
        localeId: localeId,
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          listenMode: stt.ListenMode.dictation,
          cancelOnError: false,
        ),
        listenFor: const Duration(minutes: 2),
        pauseFor: const Duration(seconds: 3),
      );
      return true;
    } catch (e) {
      debugPrint('speech start failed: $e');
      return false;
    }
  }

  Future<void> stop() async {
    if (_stt.isListening) await _stt.stop();
  }

  Future<void> cancel() async {
    if (_stt.isListening) await _stt.cancel();
  }
}
