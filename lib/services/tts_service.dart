import 'tts_service_io.dart' if (dart.library.js_interop) 'tts_service_web.dart';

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

/// Creates the platform-appropriate [TtsService] implementation.
TtsService createTtsService() => createPlatformTtsService();
