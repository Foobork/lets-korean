import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_korean/main.dart';
import 'package:lets_korean/services/storage_service.dart';
import 'package:lets_korean/services/tts_service.dart';

class InMemoryStorageService implements StorageService {
  double _speechRate = SharedPreferencesStorageService.defaultSpeechRate;
  Set<String> _learnedIds = <String>{};

  @override
  Future<double> getSpeechRate() async => _speechRate;

  @override
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
  }

  @override
  Future<Set<String>> getLearnedIds() async => Set<String>.from(_learnedIds);

  @override
  Future<void> setLearnedIds(Set<String> ids) async {
    _learnedIds = Set<String>.from(ids);
  }
}

class FakeTtsService implements TtsService {
  final List<String> spokenTexts = [];
  double? lastSpeechRate;
  bool initialized = false;

  @override
  Future<void> init() async {
    initialized = true;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    lastSpeechRate = rate;
  }

  @override
  Future<String?> speak(String text) async {
    spokenTexts.add(text);
    return null;
  }

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

void main() {
  testWidgets('Displays Korean phrases, plays TTS, and toggles learned state', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryStorageService();
    final tts = FakeTtsService();

    await tester.pumpWidget(
      LetsKoreanApp(
        storageService: storage,
        ttsService: tts,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('안녕하세요'), findsOneWidget);
    expect(find.text('0 / 12 learned'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pump();
    expect(tts.spokenTexts, ['안녕하세요']);

    await tester.tap(find.byIcon(Icons.check_circle_outline).first);
    await tester.pump();
    expect(find.text('1 / 12 learned'), findsOneWidget);
    expect(await storage.getLearnedIds(), {'greet_hello'});
  });
}
