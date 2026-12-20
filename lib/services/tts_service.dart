import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Abstract text-to-speech service for Korean pronunciation playback.
abstract class TtsService {
  Future<void> init();
  Future<void> setSpeechRate(double rate);

  /// Speaks [text] in Korean. Returns a user-facing warning/error message if
  /// playback could not be started or no Korean voice is available.
  Future<String?> speak(String text);
  Future<void> stop();
  void dispose();
}

/// [FlutterTts]-backed implementation configured for Korean (`ko-KR`).
class FlutterTtsService implements TtsService {
  FlutterTtsService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _languageConfigured = false;
  String? _lastError;

  @override
  Future<void> init() async {
    _tts.setErrorHandler((dynamic message) {
      _lastError = message?.toString();
      debugPrint('TTS error: $_lastError');
    });

    try {
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _ensureKoreanLanguage();
    } catch (e) {
      debugPrint('TTS initialization warning: $e');
    }
  }

  Future<bool> _ensureKoreanLanguage() async {
    if (_languageConfigured) return true;
    try {
      final isAvailable = await _tts.isLanguageAvailable('ko-KR');
      if (isAvailable == true) {
        await _tts.setLanguage('ko-KR');
        _languageConfigured = true;
        return true;
      }

      // Check voices list directly (handles browsers where voices load async).
      final voices = await _tts.getVoices;
      if (voices is List) {
        for (final voice in voices) {
          if (voice is Map) {
            final locale = (voice['locale'] ?? '').toString().toLowerCase();
            if (locale.startsWith('ko')) {
              await _tts.setVoice({
                'name': (voice['name'] ?? '').toString(),
                'locale': (voice['locale'] ?? '').toString(),
              });
              _languageConfigured = true;
              return true;
            }
          }
        }
      }

      await _tts.setLanguage('ko-KR');
    } catch (e) {
      debugPrint('TTS language setup warning: $e');
    }
    return false;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    try {
      await _tts.setSpeechRate(rate);
    } catch (e) {
      debugPrint('TTS setSpeechRate warning: $e');
    }
  }

  @override
  Future<String?> speak(String text) async {
    _lastError = null;
    final hasKoreanVoice = await _ensureKoreanLanguage();

    try {
      // On Web, calling stop() immediately before speak() can leave
      // flutter_tts_web's internal ttsState out of sync with synth.cancel().
      if (!kIsWeb) {
        await _tts.stop();
      }
      final result = await _tts.speak(text);
      if (result == 0) {
        return 'Audio playback failed. Check your device volume and Korean TTS voice.';
      }
      if (_lastError != null) {
        return 'TTS error: $_lastError';
      }
      if (!hasKoreanVoice) {
        return 'No Korean (ko-KR) voice detected in this browser/OS. '
            'Install a Korean voice in system settings or try Chrome/Edge.';
      }
      return null;
    } catch (e) {
      debugPrint('TTS speak warning: $e');
      return 'Audio playback error: $e';
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop warning: $e');
    }
  }

  @override
  void dispose() {
    _tts.stop();
  }
}
