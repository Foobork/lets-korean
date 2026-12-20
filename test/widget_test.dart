import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_korean/main.dart';
import 'package:lets_korean/services/pronunciation_scorer.dart';
import 'package:lets_korean/services/storage_service.dart';
import 'package:lets_korean/services/stt_service.dart';
import 'package:lets_korean/services/tts_service.dart';

class InMemoryStorageService implements StorageService {
  double _speechRate = SharedPreferencesStorageService.defaultSpeechRate;
  Set<String> _learnedIds = <String>{};
  bool _showRomanization = true;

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

  @override
  Future<bool> getShowRomanization() async => _showRomanization;

  @override
  Future<void> setShowRomanization(bool show) async {
    _showRomanization = show;
  }
}

class FakeTtsService implements TtsService {
  final List<String> spokenTexts = [];
  double? lastSpeechRate;

  @override
  Future<void> init() async {}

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

class FakeSttService implements SttService {
  bool _listening = false;
  void Function(String recognizedText, bool isFinal)? _onResult;

  @override
  bool get isAvailable => true;

  @override
  bool get isListening => _listening;

  @override
  String? get lastError => null;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async => true;

  @override
  Future<bool> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
  }) async {
    _listening = true;
    _onResult = onResult;
    return true;
  }

  void emitResult(String text, {bool isFinal = true}) {
    if (isFinal) _listening = false;
    _onResult?.call(text, isFinal);
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }

  @override
  void dispose() {}
}

void main() {
  group('PronunciationScorer', () {
    test('scores exact match as 100%', () {
      final result = PronunciationScorer.evaluate(
        target: '안녕하세요',
        recognized: '안녕하세요',
      );
      expect(result.score, 100);
      expect(result.feedbackLabel, 'Great!');
      expect(result.syllableMatches.every((m) => m.matched), isTrue);
    });

    test('uses Jamo decomposition for partial Hangul similarity', () {
      final result = PronunciationScorer.evaluate(
        target: '안',
        recognized: '앙',
      );
      // ㅇ + ㅏ + ㄴ vs ㅇ + ㅏ + ㅇ => 2/3 Jamo match (~67%)
      expect(result.score, 67);
      expect(result.feedbackLabel, 'Close');
    });

    test('ignores spaces and punctuation', () {
      final result = PronunciationScorer.evaluate(
        target: '얼마예요?',
        recognized: '얼마예요',
      );
      expect(result.score, 100);
    });
  });

  testWidgets(
    'Displays Korean phrases, plays TTS, evaluates speech, and toggles learned state',
    (WidgetTester tester) async {
      final storage = InMemoryStorageService();
      final tts = FakeTtsService();
      final stt = FakeSttService();

      await tester.pumpWidget(
        LetsKoreanApp(
          storageService: storage,
          ttsService: tts,
          sttService: stt,
          useGoogleFonts: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('안녕하세요'), findsOneWidget);
      expect(find.text('0 / 12 learned'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.volume_up).first);
      await tester.pump();
      expect(tts.spokenTexts, ['안녕하세요']);

      await tester.tap(find.byIcon(Icons.mic).first);
      await tester.pump();
      expect(find.text('Listening in Korean...'), findsOneWidget);

      stt.emitResult('안녕하세요', isFinal: true);
      await tester.pump();
      expect(find.text('100% · Great!'), findsOneWidget);
      expect(find.text('Heard: 안녕하세요'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.check_circle_outline).first);
      await tester.pump();
      expect(find.text('1 / 12 learned'), findsOneWidget);
      expect(await storage.getLearnedIds(), {'greet_hello'});

      // Toggle romanization off
      expect(find.text('annyeonghaseyo'), findsOneWidget);
      await tester.tap(find.byTooltip('Hide romanization'));
      await tester.pump();
      expect(find.text('annyeonghaseyo'), findsNothing);
      expect(await storage.getShowRomanization(), isFalse);

      // Switch to Hangul tab and tap a consonant
      await tester.tap(find.text('Hangul'));
      await tester.pumpAndSettle();
      expect(find.text('Basic Consonants (자음) — 14 core consonants'), findsOneWidget);
      await tester.tap(find.text('ㄴ').first);
      await tester.pump();
      expect(tts.spokenTexts.last, '나');
    },
  );
}
