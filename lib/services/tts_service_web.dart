import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'tts_service.dart';

TtsService createPlatformTtsService() => WebTtsService();

/// Direct Web Speech API (`window.speechSynthesis`) implementation for browsers.
///
/// Avoids `flutter_tts_web`'s internal `ttsState` lockups by creating a fresh
/// [web.SpeechSynthesisUtterance] per utterance and preferring local `ko` voices.
class WebTtsService implements TtsService {
  double _speechRate = 0.45;
  web.SpeechSynthesisUtterance? _activeUtterance;

  @override
  Future<void> init() async {
    // Trigger initial voice list loading in Chromium.
    web.window.speechSynthesis.getVoices();
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
  }

  @override
  Future<String?> speak(String text) async {
    try {
      final synth = web.window.speechSynthesis;
      synth.cancel();

      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = 'ko-KR';
      // App slider is 0.25..0.85 (0.50 = normal on native); map to Web 0.5..1.7.
      utterance.rate = (_speechRate * 2.0).clamp(0.5, 1.7);
      utterance.pitch = 1.0;
      utterance.volume = 1.0;

      final voices = synth.getVoices().toDart;
      final koreanVoices = voices
          .where((v) => v.lang.toLowerCase().startsWith('ko'))
          .toList();

      if (koreanVoices.isNotEmpty) {
        final localVoice = koreanVoices.where((v) => v.localService).toList();
        final chosen = localVoice.isNotEmpty
            ? localVoice.first
            : koreanVoices.first;
        utterance.voice = chosen;
        utterance.lang = chosen.lang;
      }

      // Keep reference until end/error so GC doesn't collect callbacks.
      _activeUtterance = utterance;
      utterance.onend = ((web.Event _) {
        if (identical(_activeUtterance, utterance)) {
          _activeUtterance = null;
        }
      }).toJS;
      utterance.onerror = ((web.Event _) {
        if (identical(_activeUtterance, utterance)) {
          _activeUtterance = null;
        }
      }).toJS;

      synth.resume();
      synth.speak(utterance);

      if (voices.isNotEmpty && koreanVoices.isEmpty) {
        return 'No Korean (ko-KR) voice found in Chrome. '
            'Install Korean speech in Windows Settings or try Edge.';
      }
      return null;
    } catch (e) {
      return 'Browser audio playback error: $e';
    }
  }

  @override
  Future<void> stop() async {
    web.window.speechSynthesis.cancel();
    _activeUtterance = null;
  }

  @override
  void dispose() {
    web.window.speechSynthesis.cancel();
    _activeUtterance = null;
  }
}
