import 'package:flutter/material.dart';

import '../models/hangul_char.dart';
import '../services/pronunciation_scorer.dart';

class HangulScreen extends StatefulWidget {
  const HangulScreen({
    super.key,
    required this.showRomanization,
    required this.onSpeak,
    required this.onPractice,
    required this.listeningId,
    required this.liveTranscript,
    required this.pronunciationResults,
  });

  final bool showRomanization;
  final Future<void> Function(String text) onSpeak;
  final Future<void> Function(String id, String targetText) onPractice;
  final String? listeningId;
  final String liveTranscript;
  final Map<String, PronunciationResult> pronunciationResults;

  @override
  State<HangulScreen> createState() => _HangulScreenState();
}

class _HangulScreenState extends State<HangulScreen> {
  HangulGroup _selectedGroup = HangulGroup.consonants;
  HangulChar _selectedChar = hangulCurriculum.first;

  List<HangulChar> get _groupChars =>
      hangulCurriculum.where((c) => c.group == _selectedGroup).toList();

  String _practiceId(HangulChar ch) => 'hangul_${ch.symbol}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedId = _practiceId(_selectedChar);
    final isListening = widget.listeningId == selectedId;
    final result = widget.pronunciationResults[selectedId];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: HangulGroup.values.map((group) {
            return ChoiceChip(
              label: Text(group.title.split(' (').first),
              selected: group == _selectedGroup,
              onSelected: (_) {
                final chars = hangulCurriculum
                    .where((c) => c.group == group)
                    .toList();
                setState(() {
                  _selectedGroup = group;
                  if (chars.isNotEmpty) {
                    _selectedChar = chars.first;
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _selectedChar.symbol,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_selectedChar.name} · sample: ${_selectedChar.speakText}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (widget.showRomanization) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Sound: ${_selectedChar.romanization}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                          if (_selectedChar.tip.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              _selectedChar.tip,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Listen (${_selectedChar.speakText})',
                      onPressed: () => widget.onSpeak(_selectedChar.speakText),
                      icon: const Icon(Icons.volume_up),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: isListening
                          ? 'Stop listening'
                          : 'Practice (${_selectedChar.speakText})',
                      onPressed: () => widget.onPractice(
                        selectedId,
                        _selectedChar.speakText,
                      ),
                      style: isListening
                          ? IconButton.styleFrom(
                              backgroundColor: theme.colorScheme.errorContainer,
                              foregroundColor:
                                  theme.colorScheme.onErrorContainer,
                            )
                          : null,
                      icon: Icon(isListening ? Icons.stop : Icons.mic),
                    ),
                  ],
                ),
                if (isListening) ...[
                  const SizedBox(height: 10),
                  Text(
                    widget.liveTranscript.isEmpty
                        ? 'Listening for "${_selectedChar.speakText}"...'
                        : 'Listening: ${widget.liveTranscript}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ] else if (result != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${result.score}% · ${result.feedbackLabel} (Heard: ${result.recognized})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${_selectedGroup.title} — ${_selectedGroup.subtitle}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 104,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemCount: _groupChars.length,
          itemBuilder: (context, index) {
            final ch = _groupChars[index];
            final isSelected = ch.symbol == _selectedChar.symbol;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() => _selectedChar = ch);
                widget.onSpeak(ch.speakText);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ch.symbol,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (widget.showRomanization) ...[
                      const SizedBox(height: 2),
                      Text(
                        ch.romanization,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
