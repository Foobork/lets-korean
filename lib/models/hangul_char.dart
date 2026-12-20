enum HangulGroup {
  consonants('Basic Consonants (자음)', '14 core consonants'),
  vowels('Basic Vowels (모음)', '10 core vowels'),
  doubleConsonants('Double Consonants (쌍자음)', '5 tense consonants'),
  compoundVowels('Compound Vowels (복합모음)', '11 combined vowels'),
  batchim('Batchim Examples (받침)', 'Final consonant sounds');

  const HangulGroup(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// A Hangul Jamo or Batchim example item with TTS sound sample and romanization.
class HangulChar {
  const HangulChar({
    required this.symbol,
    required this.romanization,
    required this.name,
    required this.speakText,
    required this.group,
    this.tip = '',
  });

  final String symbol;
  final String romanization;
  final String name;
  final String speakText;
  final HangulGroup group;
  final String tip;
}

const List<HangulChar> hangulCurriculum = [
  // 14 Basic Consonants
  HangulChar(
    symbol: 'ㄱ',
    romanization: 'g / k',
    name: '기역',
    speakText: '가',
    group: HangulGroup.consonants,
    tip: 'Soft "g" at start, unreleased "k" at end',
  ),
  HangulChar(
    symbol: 'ㄴ',
    romanization: 'n',
    name: '니은',
    speakText: '나',
    group: HangulGroup.consonants,
  ),
  HangulChar(
    symbol: 'ㄷ',
    romanization: 'd / t',
    name: '디귿',
    speakText: '다',
    group: HangulGroup.consonants,
  ),
  HangulChar(
    symbol: 'ㄹ',
    romanization: 'r / l',
    name: '리을',
    speakText: '라',
    group: HangulGroup.consonants,
    tip: 'Flapped "r" between vowels, "l" at end',
  ),
  HangulChar(
    symbol: 'ㅁ',
    romanization: 'm',
    name: '미음',
    speakText: '마',
    group: HangulGroup.consonants,
  ),
  HangulChar(
    symbol: 'ㅂ',
    romanization: 'b / p',
    name: '비읍',
    speakText: '바',
    group: HangulGroup.consonants,
  ),
  HangulChar(
    symbol: 'ㅅ',
    romanization: 's / sh',
    name: '시옷',
    speakText: '사',
    group: HangulGroup.consonants,
    tip: 'Sounds like "sh" before 이 (시)',
  ),
  HangulChar(
    symbol: 'ㅇ',
    romanization: '- / ng',
    name: '이응',
    speakText: '아',
    group: HangulGroup.consonants,
    tip: 'Silent at start, "ng" as batchim',
  ),
  HangulChar(
    symbol: 'ㅈ',
    romanization: 'j',
    name: '지읒',
    speakText: '자',
    group: HangulGroup.consonants,
  ),
  HangulChar(
    symbol: 'ㅊ',
    romanization: 'ch',
    name: '치읓',
    speakText: '차',
    group: HangulGroup.consonants,
    tip: 'Aspirated "ch" with a burst of air',
  ),
  HangulChar(
    symbol: 'ㅋ',
    romanization: 'k',
    name: '키읔',
    speakText: '카',
    group: HangulGroup.consonants,
    tip: 'Aspirated "k"',
  ),
  HangulChar(
    symbol: 'ㅌ',
    romanization: 't',
    name: '티읕',
    speakText: '타',
    group: HangulGroup.consonants,
    tip: 'Aspirated "t"',
  ),
  HangulChar(
    symbol: 'ㅍ',
    romanization: 'p',
    name: '피읖',
    speakText: '파',
    group: HangulGroup.consonants,
    tip: 'Aspirated "p"',
  ),
  HangulChar(
    symbol: 'ㅎ',
    romanization: 'h',
    name: '히읗',
    speakText: '하',
    group: HangulGroup.consonants,
  ),

  // 10 Basic Vowels
  HangulChar(
    symbol: 'ㅏ',
    romanization: 'a',
    name: '아',
    speakText: '아',
    group: HangulGroup.vowels,
    tip: '"a" as in father',
  ),
  HangulChar(
    symbol: 'ㅑ',
    romanization: 'ya',
    name: '야',
    speakText: '야',
    group: HangulGroup.vowels,
  ),
  HangulChar(
    symbol: 'ㅓ',
    romanization: 'eo',
    name: '어',
    speakText: '어',
    group: HangulGroup.vowels,
    tip: 'Open "uh" / "aw" sound',
  ),
  HangulChar(
    symbol: 'ㅕ',
    romanization: 'yeo',
    name: '여',
    speakText: '여',
    group: HangulGroup.vowels,
  ),
  HangulChar(
    symbol: 'ㅗ',
    romanization: 'o',
    name: '오',
    speakText: '오',
    group: HangulGroup.vowels,
    tip: 'Rounded "o"',
  ),
  HangulChar(
    symbol: 'ㅛ',
    romanization: 'yo',
    name: '요',
    speakText: '요',
    group: HangulGroup.vowels,
  ),
  HangulChar(
    symbol: 'ㅜ',
    romanization: 'u',
    name: '우',
    speakText: '우',
    group: HangulGroup.vowels,
    tip: '"oo" as in moon',
  ),
  HangulChar(
    symbol: 'ㅠ',
    romanization: 'yu',
    name: '유',
    speakText: '유',
    group: HangulGroup.vowels,
  ),
  HangulChar(
    symbol: 'ㅡ',
    romanization: 'eu',
    name: '으',
    speakText: '으',
    group: HangulGroup.vowels,
    tip: 'Unrounded lips, flat tongue',
  ),
  HangulChar(
    symbol: 'ㅣ',
    romanization: 'i',
    name: '이',
    speakText: '이',
    group: HangulGroup.vowels,
    tip: '"ee" as in see',
  ),

  // 5 Double (Tense) Consonants
  HangulChar(
    symbol: 'ㄲ',
    romanization: 'kk',
    name: '쌍기역',
    speakText: '까',
    group: HangulGroup.doubleConsonants,
  ),
  HangulChar(
    symbol: 'ㄸ',
    romanization: 'tt',
    name: '쌍디귿',
    speakText: '따',
    group: HangulGroup.doubleConsonants,
  ),
  HangulChar(
    symbol: 'ㅃ',
    romanization: 'pp',
    name: '쌍비읍',
    speakText: '빠',
    group: HangulGroup.doubleConsonants,
  ),
  HangulChar(
    symbol: 'ㅆ',
    romanization: 'ss',
    name: '쌍시옷',
    speakText: '싸',
    group: HangulGroup.doubleConsonants,
  ),
  HangulChar(
    symbol: 'ㅉ',
    romanization: 'jj',
    name: '쌍지읒',
    speakText: '짜',
    group: HangulGroup.doubleConsonants,
  ),

  // 11 Compound Vowels
  HangulChar(
    symbol: 'ㅐ',
    romanization: 'ae',
    name: '애',
    speakText: '애',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅒ',
    romanization: 'yae',
    name: '얘',
    speakText: '얘',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅔ',
    romanization: 'e',
    name: '에',
    speakText: '에',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅖ',
    romanization: 'ye',
    name: '예',
    speakText: '예',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅘ',
    romanization: 'wa',
    name: '와',
    speakText: '와',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅙ',
    romanization: 'wae',
    name: '왜',
    speakText: '왜',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅚ',
    romanization: 'oe',
    name: '외',
    speakText: '외',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅝ',
    romanization: 'wo',
    name: '워',
    speakText: '워',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅞ',
    romanization: 'we',
    name: '웨',
    speakText: '웨',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅟ',
    romanization: 'wi',
    name: '위',
    speakText: '위',
    group: HangulGroup.compoundVowels,
  ),
  HangulChar(
    symbol: 'ㅢ',
    romanization: 'ui',
    name: '의',
    speakText: '의',
    group: HangulGroup.compoundVowels,
  ),

  // Batchim (Final Consonant) Examples
  HangulChar(
    symbol: '안',
    romanization: 'an',
    name: 'ㅇ+ㅏ+ㄴ',
    speakText: '안',
    group: HangulGroup.batchim,
    tip: 'Final ㄴ sounds like "n"',
  ),
  HangulChar(
    symbol: '앙',
    romanization: 'ang',
    name: 'ㅇ+ㅏ+ㅇ',
    speakText: '앙',
    group: HangulGroup.batchim,
    tip: 'Final ㅇ sounds like "ng"',
  ),
  HangulChar(
    symbol: '밥',
    romanization: 'bap',
    name: 'ㅂ+ㅏ+ㅂ',
    speakText: '밥',
    group: HangulGroup.batchim,
    tip: 'Final ㅂ is an unreleased "p"',
  ),
  HangulChar(
    symbol: '물',
    romanization: 'mul',
    name: 'ㅁ+ㅜ+ㄹ',
    speakText: '물',
    group: HangulGroup.batchim,
    tip: 'Final ㄹ sounds like "l"',
  ),
  HangulChar(
    symbol: '책',
    romanization: 'chaek',
    name: 'ㅊ+ㅐ+ㄱ',
    speakText: '책',
    group: HangulGroup.batchim,
    tip: 'Final ㄱ is an unreleased "k"',
  ),
  HangulChar(
    symbol: '꽃',
    romanization: 'kkot',
    name: 'ㄲ+ㅗ+ㅊ',
    speakText: '꽃',
    group: HangulGroup.batchim,
    tip: 'Final ㅊ/ㅅ/ㅈ/ㅌ reduce to unreleased "t"',
  ),
];
