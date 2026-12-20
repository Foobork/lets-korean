import 'package:shared_preferences/shared_preferences.dart';

/// Abstract storage interface for Web/macOS/Windows compatibility.
abstract class StorageService {
  Future<double> getSpeechRate();
  Future<void> setSpeechRate(double rate);

  Future<Set<String>> getLearnedIds();
  Future<void> setLearnedIds(Set<String> ids);
}

/// Persists user preferences and progress using [SharedPreferences].
class SharedPreferencesStorageService implements StorageService {
  static const String _speechRateKey = 'speech_rate';
  static const String _learnedIdsKey = 'learned_ids';
  static const double defaultSpeechRate = 0.45;

  @override
  Future<double> getSpeechRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_speechRateKey) ?? defaultSpeechRate;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_speechRateKey, rate);
  }

  @override
  Future<Set<String>> getLearnedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_learnedIdsKey) ?? const <String>[];
    return list.toSet();
  }

  @override
  Future<void> setLearnedIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_learnedIdsKey, ids.toList()..sort());
  }
}
