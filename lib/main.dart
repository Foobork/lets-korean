import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/vocab_item.dart';
import 'screens/hangul_screen.dart';
import 'services/pronunciation_scorer.dart';
import 'services/storage_service.dart';
import 'services/stt_service.dart';
import 'services/tts_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    LetsKoreanApp(
      storageService: SharedPreferencesStorageService(),
      ttsService: createTtsService(),
      sttService: SpeechToTextService(),
    ),
  );
}

class LetsKoreanApp extends StatelessWidget {
  const LetsKoreanApp({
    super.key,
    required this.storageService,
    required this.ttsService,
    this.sttService,
    this.useGoogleFonts = true,
  });

  final StorageService storageService;
  final TtsService ttsService;
  final SttService? sttService;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1E5AA8),
        brightness: Brightness.light,
      ),
      fontFamily: useGoogleFonts ? GoogleFonts.notoSansKr().fontFamily : null,
      useMaterial3: true,
    );

    return MaterialApp(
      title: "Let's Korean",
      debugShowCheckedModeBanner: false,
      theme: baseTheme,
      home: StudyHomePage(
        storageService: storageService,
        ttsService: ttsService,
        sttService: sttService ?? SpeechToTextService(),
      ),
    );
  }
}

class StudyHomePage extends StatefulWidget {
  const StudyHomePage({
    super.key,
    required this.storageService,
    required this.ttsService,
    required this.sttService,
    this.items = starterVocab,
  });

  final StorageService storageService;
  final TtsService ttsService;
  final SttService sttService;
  final List<VocabItem> items;

  @override
  State<StudyHomePage> createState() => _StudyHomePageState();
}

class _StudyHomePageState extends State<StudyHomePage> {
  static const String _allCategory = 'All';

  int _tabIndex = 0;
  double _speechRate = SharedPreferencesStorageService.defaultSpeechRate;
  Set<String> _learnedIds = <String>{};
  bool _showRomanization = true;
  String _selectedCategory = _allCategory;
  bool _isLoading = true;

  String? _listeningId;
  String _liveTranscript = '';
  final Map<String, PronunciationResult> _pronunciationResults = {};

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    widget.ttsService.dispose();
    widget.sttService.dispose();
    super.dispose();
  }

  Future<void> _speakText(String text) async {
    final warning = await widget.ttsService.speak(text);
    if (!mounted || warning == null) return;
    _showMessage(warning);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _togglePractice(String id, String targetText) async {
    if (_listeningId == id) {
      await widget.sttService.stopListening();
      if (!mounted) return;
      setState(() => _listeningId = null);
      return;
    }

    if (_listeningId != null) {
      await widget.sttService.stopListening();
    }

    final available = await widget.sttService.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          setState(() => _listeningId = null);
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() => _listeningId = null);
        _showMessage('Speech recognition error: $error');
      },
    );

    if (!mounted) return;
    if (!available) {
      final detail = widget.sttService.lastError;
      _showMessage(
        detail == null || detail.isEmpty
            ? 'Speech recognition is not available on this browser/device. '
                  'Allow microphone access or try Chrome/Edge/macOS.'
            : 'Speech recognition unavailable ($detail).',
      );
      return;
    }

    setState(() {
      _listeningId = id;
      _liveTranscript = '';
    });

    final started = await widget.sttService.startListening(
      onResult: (recognizedText, isFinal) {
        if (!mounted) return;
        final result = PronunciationScorer.evaluate(
          target: targetText,
          recognized: recognizedText,
        );
        setState(() {
          _liveTranscript = recognizedText;
          if (recognizedText.trim().isNotEmpty) {
            _pronunciationResults[id] = result;
          }
          if (isFinal) {
            _listeningId = null;
          }
        });
      },
    );

    if (!mounted) return;
    if (!started) {
      setState(() => _listeningId = null);
      _showMessage('Could not start microphone listening.');
    }
  }

  Future<void> _loadState() async {
    final results = await Future.wait([
      widget.storageService.getSpeechRate(),
      widget.storageService.getLearnedIds(),
      widget.storageService.getShowRomanization(),
      widget.ttsService.init(),
    ]);
    final rate = results[0] as double;
    final learned = results[1] as Set<String>;
    final showRom = results[2] as bool;
    await widget.ttsService.setSpeechRate(rate);

    if (!mounted) return;
    setState(() {
      _speechRate = rate;
      _learnedIds = learned;
      _showRomanization = showRom;
      _isLoading = false;
    });
  }

  Future<void> _updateSpeechRate(double rate) async {
    setState(() => _speechRate = rate);
    await widget.ttsService.setSpeechRate(rate);
    await widget.storageService.setSpeechRate(rate);
  }

  Future<void> _toggleRomanization() async {
    final next = !_showRomanization;
    setState(() => _showRomanization = next);
    await widget.storageService.setShowRomanization(next);
  }

  Future<void> _toggleLearned(String id) async {
    final updated = Set<String>.from(_learnedIds);
    if (!updated.add(id)) {
      updated.remove(id);
    }
    setState(() => _learnedIds = updated);
    await widget.storageService.setLearnedIds(updated);
  }

  List<String> get _categories {
    final cats = widget.items.map((e) => e.category).toSet().toList()..sort();
    return [_allCategory, ...cats];
  }

  List<VocabItem> get _filteredItems {
    if (_selectedCategory == _allCategory) return widget.items;
    return widget.items
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learnedCount = _learnedIds.length;
    final totalCount = widget.items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Let's Korean · 한국어"),
        actions: [
          IconButton(
            tooltip: _showRomanization
                ? 'Hide romanization'
                : 'Show romanization',
            onPressed: _toggleRomanization,
            icon: Icon(
              _showRomanization ? Icons.abc : Icons.abc_outlined,
              color: _showRomanization ? theme.colorScheme.primary : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                '$learnedCount / $totalCount learned',
                style: theme.textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _tabIndex == 0
                    ? Column(
                        children: [
                          _ControlsPanel(
                            categories: _categories,
                            selectedCategory: _selectedCategory,
                            speechRate: _speechRate,
                            onCategorySelected: (cat) {
                              setState(() => _selectedCategory = cat);
                            },
                            onSpeechRateChanged: _updateSpeechRate,
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: _filteredItems.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _filteredItems[index];
                                final isLearned = _learnedIds.contains(item.id);
                                final isListening = _listeningId == item.id;
                                return _VocabCard(
                                  item: item,
                                  isLearned: isLearned,
                                  showRomanization: _showRomanization,
                                  isListening: isListening,
                                  liveTranscript: isListening
                                      ? _liveTranscript
                                      : '',
                                  pronunciationResult:
                                      _pronunciationResults[item.id],
                                  onSpeak: () => _speakText(item.hangul),
                                  onPractice: () =>
                                      _togglePractice(item.id, item.hangul),
                                  onToggleLearned: () =>
                                      _toggleLearned(item.id),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    : HangulScreen(
                        showRomanization: _showRomanization,
                        onSpeak: _speakText,
                        onPractice: _togglePractice,
                        listeningId: _listeningId,
                        liveTranscript: _liveTranscript,
                        pronunciationResults: _pronunciationResults,
                      ),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Phrases',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Hangul',
          ),
        ],
      ),
    );
  }
}

class _ControlsPanel extends StatelessWidget {
  const _ControlsPanel({
    required this.categories,
    required this.selectedCategory,
    required this.speechRate,
    required this.onCategorySelected,
    required this.onSpeechRateChanged,
  });

  final List<String> categories;
  final String selectedCategory;
  final double speechRate;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<double> onSpeechRateChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              return ChoiceChip(
                label: Text(cat),
                selected: cat == selectedCategory,
                onSelected: (_) => onCategorySelected(cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.speed, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Speech speed: ${speechRate.toStringAsFixed(2)}x',
                style: theme.textTheme.bodyMedium,
              ),
              Expanded(
                child: Slider(
                  value: speechRate,
                  min: 0.25,
                  max: 0.85,
                  divisions: 12,
                  onChanged: onSpeechRateChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VocabCard extends StatelessWidget {
  const _VocabCard({
    required this.item,
    required this.isLearned,
    required this.showRomanization,
    required this.isListening,
    required this.liveTranscript,
    required this.pronunciationResult,
    required this.onSpeak,
    required this.onPractice,
    required this.onToggleLearned,
  });

  final VocabItem item;
  final bool isLearned;
  final bool showRomanization;
  final bool isListening;
  final String liveTranscript;
  final PronunciationResult? pronunciationResult;
  final VoidCallback onSpeak;
  final VoidCallback onPractice;
  final VoidCallback onToggleLearned;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: isLearned ? 0 : 1,
      color: isLearned
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.hangul,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (showRomanization) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.romanization,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(item.english, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Listen (ko-KR)',
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: isListening
                      ? 'Stop listening'
                      : 'Practice speaking (ko-KR)',
                  onPressed: onPractice,
                  style: isListening
                      ? IconButton.styleFrom(
                          backgroundColor: theme.colorScheme.errorContainer,
                          foregroundColor: theme.colorScheme.onErrorContainer,
                        )
                      : null,
                  icon: Icon(isListening ? Icons.stop : Icons.mic),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: isLearned ? 'Mark as unlearned' : 'Mark as learned',
                  onPressed: onToggleLearned,
                  icon: Icon(
                    isLearned ? Icons.check_circle : Icons.check_circle_outline,
                    color: isLearned ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
            ),
            if (isListening) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      liveTranscript.isEmpty
                          ? 'Listening in Korean...'
                          : 'Listening: $liveTranscript',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (pronunciationResult != null) ...[
              const SizedBox(height: 10),
              _PronunciationFeedbackBanner(result: pronunciationResult!),
            ],
          ],
        ),
      ),
    );
  }
}

class _PronunciationFeedbackBanner extends StatelessWidget {
  const _PronunciationFeedbackBanner({required this.result});

  final PronunciationResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color badgeColor;
    if (result.score >= 85) {
      badgeColor = const Color(0xFF1B7F3B);
    } else if (result.score >= 60) {
      badgeColor = const Color(0xFFB45309);
    } else {
      badgeColor = theme.colorScheme.error;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${result.score}% · ${result.feedbackLabel}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Heard: ${result.recognized}',
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (result.syllableMatches.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: result.syllableMatches.map((m) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: m.matched
                        ? const Color(0xFF1B7F3B).withValues(alpha: 0.12)
                        : theme.colorScheme.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    m.syllable,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: m.matched
                          ? const Color(0xFF1B7F3B)
                          : theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
