import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'tts_service.dart';

TtsService createPlatformTtsService() => WebTtsService();

/// Direct Web Speech API (`window.speechSynthesis`) implementation for browsers.
///
/// Avoids `flutter_tts_web`'s internal `ttsState` lockups and guards against
/// Chromium's `cancel()` + immediate `speak()` race condition.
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
      if (synth.speaking || synth.pending) {
        synth.cancel();
        // Chromium often drops speak() if called in the same turn as cancel().
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
      if (synth.paused) {
        synth.resume();
      }

      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = 'ko-KR';
      // App slider is 0.25..0.85; map to Web 0.60..1.20 so higher settings
      // stay natural and avoid clipping phonemes in Chrome's Google voice.
      final normalized = ((_speechRate - 0.25) / 0.60).clamp(0.0, 1.0);
      utterance.rate = 0.60 + normalized * 0.60;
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
        debugPrint(
          'WebTtsService: speaking "$text" with voice="${chosen.name}" '
          'lang="${chosen.lang}" local=${chosen.localService}',
        );
      } else {
        debugPrint(
          'WebTtsService: no ko voice in ${voices.length} voices; '
          'falling back to lang=ko-KR',
        );
      }

      final errorCompleter = Completer<String?>();
      _activeUtterance = utterance;
      utterance.onstart = ((web.Event _) {
        if (!errorCompleter.isCompleted) {
          errorCompleter.complete(null);
        }
      }).toJS;
      utterance.onend = ((web.Event _) {
        if (identical(_activeUtterance, utterance)) {
          _activeUtterance = null;
        }
        if (!errorCompleter.isCompleted) {
          errorCompleter.complete(null);
        }
      }).toJS;
      utterance.onerror = ((web.SpeechSynthesisErrorEvent event) {
        if (identical(_activeUtterance, utterance)) {
          _activeUtterance = null;
        }
        debugPrint('WebTtsService error: ${event.error}');
        if (!errorCompleter.isCompleted) {
          errorCompleter.complete('Speech error: ${event.error}');
        }
      }).toJS;

      synth.speak(utterance);

      if (voices.isNotEmpty && koreanVoices.isEmpty) {
        return 'No Korean (ko-KR) voice found in Chrome (${voices.length} voices). '
            'Install Korean speech in Windows Settings or try Edge.';
      }

      // Wait briefly to catch immediate synthesis errors without blocking long utterances.
      return await errorCompleter.future.timeout(
        const Duration(milliseconds: 350),
        onTimeout: () => null,
      );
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
