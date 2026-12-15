import 'package:flutter_tts/flutter_tts.dart';

import 'strings.dart';

/// Says the translated words out loud, in the on-screen language when the device
/// has a voice for it, otherwise in English. Muting is the sound button in the
/// top bar. Languages: English, Hindi, Nepali, Arabic (falls back to English).
class Speaker {
  final FlutterTts _tts = FlutterTts();
  bool muted = false;
  final _available = <Language>{};

  static const _codes = {
    Language.en: 'en-US',
    Language.hi: 'hi-IN',
    Language.ne: 'ne-NP',
    Language.ar: 'ar-SA',
  };

  /// Says [texts] (the same words in every language) in [language] if a voice
  /// for it exists, else in English.
  Future<void> say({
    required Map<Language, String> texts,
    required Language language,
  }) async {
    if (muted) return;
    var use = language;
    if (!await hasVoice(use)) use = Language.en;
    final text = texts[use] ?? texts[Language.en] ?? '';
    if (text.isEmpty) return;
    try {
      await _tts.setLanguage(_codes[use]!);
      await _tts.speak(text);
    } catch (_) {
      // No voice at all here: the words are still on the screen.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nothing was being said.
    }
  }

  /// Whether the device has a voice for [language]. Checked again until one
  /// turns up, since the browser can report its voices a moment after opening.
  Future<bool> hasVoice(Language language) async {
    if (_available.contains(language)) return true;
    try {
      if (await _tts.isLanguageAvailable(_codes[language]!) == true) {
        _available.add(language);
        return true;
      }
    } catch (_) {
      // No voices reported (yet).
    }
    return false;
  }
}
