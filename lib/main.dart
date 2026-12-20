import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/vocab_item.dart';
import 'services/storage_service.dart';
import 'services/tts_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    LetsKoreanApp(
      storageService: SharedPreferencesStorageService(),
      ttsService: FlutterTtsService(),
    ),
  );
}

class LetsKoreanApp extends StatelessWidget {
  const LetsKoreanApp({
    super.key,
    required this.storageService,
    required this.ttsService,
    this.useGoogleFonts = true,
  });

  final StorageService storageService;
  final TtsService ttsService;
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
      ),
    );
  }
}

class StudyHomePage extends StatefulWidget {
  const StudyHomePage({
    super.key,
    required this.storageService,
    required this.ttsService,
    this.items = starterVocab,
  });

  final StorageService storageService;
  final TtsService ttsService;
  final List<VocabItem> items;

  @override
  State<StudyHomePage> createState() => _StudyHomePageState();
}

class _StudyHomePageState extends State<StudyHomePage> {
  static const String _allCategory = 'All';

  double _speechRate = SharedPreferencesStorageService.defaultSpeechRate;
  Set<String> _learnedIds = <String>{};
  String _selectedCategory = _allCategory;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    widget.ttsService.dispose();
    super.dispose();
  }

  Future<void> _speakItem(VocabItem item) async {
    final warning = await widget.ttsService.speak(item.hangul);
    if (!mounted || warning == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(warning)));
  }

  Future<void> _loadState() async {
    final results = await Future.wait([
      widget.storageService.getSpeechRate(),
      widget.storageService.getLearnedIds(),
      widget.ttsService.init(),
    ]);
    final rate = results[0] as double;
    final learned = results[1] as Set<String>;
    await widget.ttsService.setSpeechRate(rate);

    if (!mounted) return;
    setState(() {
      _speechRate = rate;
      _learnedIds = learned;
      _isLoading = false;
    });
  }

  Future<void> _updateSpeechRate(double rate) async {
    setState(() => _speechRate = rate);
    await widget.ttsService.setSpeechRate(rate);
    await widget.storageService.setSpeechRate(rate);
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
                child: Column(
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
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _filteredItems[index];
                          final isLearned = _learnedIds.contains(item.id);
                          return _VocabCard(
                            item: item,
                            isLearned: isLearned,
                            onSpeak: () => _speakItem(item),
                            onToggleLearned: () => _toggleLearned(item.id),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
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
    required this.onSpeak,
    required this.onToggleLearned,
  });

  final VocabItem item;
  final bool isLearned;
  final VoidCallback onSpeak;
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
        child: Row(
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
                  const SizedBox(height: 4),
                  Text(
                    item.romanization,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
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
      ),
    );
  }
}
