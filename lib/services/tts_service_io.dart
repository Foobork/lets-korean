import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'tts_service.dart';

TtsService createPlatformTtsService() => FlutterTtsService();

/// [FlutterTts]-backed implementation for native platforms (macOS, Windows).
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
      await _tts.stop();
      final result = await _tts.speak(text);
      if (result == 0) {
        return 'Audio playback failed. Check your device volume and Korean TTS voice.';
      }
      if (_lastError != null) {
        return 'TTS error: $_lastError';
      }
      if (!hasKoreanVoice) {
        return 'No Korean (ko-KR) voice detected on this device. '
            'Install a Korean speech voice in system settings.';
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
