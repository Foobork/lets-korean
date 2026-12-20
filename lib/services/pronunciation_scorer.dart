import 'dart:math';

/// Result of comparing a spoken Korean transcript against a target phrase.
class PronunciationResult {
  const PronunciationResult({
    required this.target,
    required this.recognized,
    required this.score,
    required this.syllableMatches,
  });

  final String target;
  final String recognized;
  final int score;
  final List<SyllableMatch> syllableMatches;

  String get feedbackLabel {
    if (score >= 85) return 'Great!';
    if (score >= 60) return 'Close';
    return 'Try again';
  }
}

class SyllableMatch {
  const SyllableMatch({required this.syllable, required this.matched});

  final String syllable;
  final bool matched;
}

/// Evaluates Korean pronunciation by decomposing Hangul syllables into Jamo
/// and computing Jamo-level edit similarity plus syllable-level alignment.
class PronunciationScorer {
  static const int _hangulBase = 0xAC00;
  static const int _hangulEnd = 0xD7A3;
  static const int _jungCount = 21;
  static const int _jongCount = 28;

  static final RegExp _punctuationAndSpace = RegExp(
    r'[\s\p{P}\p{S}]',
    unicode: true,
  );

  static PronunciationResult evaluate({
    required String target,
    required String recognized,
  }) {
    final normTarget = _normalize(target);
    final normRecognized = _normalize(recognized);

    if (normTarget.isEmpty) {
      return PronunciationResult(
        target: target,
        recognized: recognized,
        score: 0,
        syllableMatches: const [],
      );
    }

    if (normRecognized.isEmpty) {
      return PronunciationResult(
        target: target,
        recognized: recognized,
        score: 0,
        syllableMatches: normTarget.runes
            .map(
              (r) => SyllableMatch(
                syllable: String.fromCharCode(r),
                matched: false,
              ),
            )
            .toList(),
      );
    }

    final targetJamo = _toJamoList(normTarget);
    final recognizedJamo = _toJamoList(normRecognized);
    final distance = _levenshtein(targetJamo, recognizedJamo);
    final maxLen = max(targetJamo.length, recognizedJamo.length);
    final similarity = maxLen == 0 ? 0.0 : (1.0 - distance / maxLen);
    final score = (similarity * 100).round().clamp(0, 100);

    final matchedIndices = _lcsMatchedTargetIndices(
      normTarget.runes.toList(),
      normRecognized.runes.toList(),
    );

    final targetRunes = normTarget.runes.toList();
    final syllableMatches = <SyllableMatch>[
      for (var i = 0; i < targetRunes.length; i++)
        SyllableMatch(
          syllable: String.fromCharCode(targetRunes[i]),
          matched: matchedIndices.contains(i),
        ),
    ];

    return PronunciationResult(
      target: target,
      recognized: recognized,
      score: score,
      syllableMatches: syllableMatches,
    );
  }

  static String _normalize(String input) =>
      input.replaceAll(_punctuationAndSpace, '').trim();

  /// Decomposes Hangul syllables into Jamo indices (`초성`, `중성`, optional `종성`).
  /// Non-Hangul code points are preserved as negative/offset tokens so they
  /// still participate in edit distance.
  static List<int> _toJamoList(String text) {
    final result = <int>[];
    for (final rune in text.runes) {
      if (rune >= _hangulBase && rune <= _hangulEnd) {
        final offset = rune - _hangulBase;
        final cho = offset ~/ (_jungCount * _jongCount);
        final jung = (offset % (_jungCount * _jongCount)) ~/ _jongCount;
        final jong = offset % _jongCount;
        result.add(cho);
        result.add(100 + jung);
        if (jong != 0) {
          result.add(200 + jong);
        }
      } else {
        result.add(1000 + rune);
      }
    }
    return result;
  }

  static int _levenshtein(List<int> a, List<int> b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = min(
          min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }

  static Set<int> _lcsMatchedTargetIndices(List<int> target, List<int> actual) {
    final m = target.length;
    final n = actual.length;
    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        if (target[i - 1] == actual[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = max(dp[i - 1][j], dp[i][j - 1]);
        }
      }
    }

    final matched = <int>{};
    var i = m;
    var j = n;
    while (i > 0 && j > 0) {
      if (target[i - 1] == actual[j - 1]) {
        matched.add(i - 1);
        i--;
        j--;
      } else if (dp[i - 1][j] >= dp[i][j - 1]) {
        i--;
      } else {
        j--;
      }
    }
    return matched;
  }
}
