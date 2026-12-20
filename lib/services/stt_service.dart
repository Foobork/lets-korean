import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Abstract speech-to-text service for Korean pronunciation practice.
abstract class SttService {
  bool get isAvailable;
  bool get isListening;
  String? get lastError;

  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  });

  Future<bool> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
  });

  Future<void> stopListening();
  void dispose();
}

/// [SpeechToText]-backed implementation configured for Korean (`ko-KR`).
class SpeechToTextService implements SttService {
  SpeechToTextService({SpeechToText? speech})
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _available = false;
  String _koreanLocaleId = 'ko_KR';
  String? _lastError;

  @override
  bool get isAvailable => _available;

  @override
  bool get isListening => _speech.isListening;

  @override
  String? get lastError => _lastError ?? _speech.lastError?.errorMsg;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    if (_available) return true;
    _lastError = null;
    try {
      _available = await _speech.initialize(
        onStatus: onStatus,
        onError: (err) {
          _lastError = err.errorMsg;
          onError?.call(err.errorMsg);
        },
      );

      if (_available) {
        final locales = await _speech.locales();
        for (final locale in locales) {
          if (locale.localeId.toLowerCase().startsWith('ko')) {
            _koreanLocaleId = locale.localeId;
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('STT initialization error: $e');
      _available = false;
      _lastError = e.toString();
      onError?.call(_lastError!);
    }
    return _available;
  }

  @override
  Future<bool> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
  }) async {
    if (!_available) {
      await initialize();
    }
    if (!_available) return false;

    try {
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: _koreanLocaleId,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 2),
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
      return true;
    } catch (e) {
      debugPrint('STT listen error: $e');
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('STT stop error: $e');
    }
  }

  @override
  void dispose() {
    _speech.cancel();
  }
}
