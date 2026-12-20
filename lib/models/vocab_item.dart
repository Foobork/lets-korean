/// A Korean vocabulary or phrase entry for study and pronunciation practice.
class VocabItem {
  const VocabItem({
    required this.id,
    required this.hangul,
    required this.romanization,
    required this.english,
    required this.category,
  });

  final String id;
  final String hangul;
  final String romanization;
  final String english;
  final String category;
}

const List<VocabItem> starterVocab = [
  VocabItem(
    id: 'greet_hello',
    hangul: '안녕하세요',
    romanization: 'annyeonghaseyo',
    english: 'Hello (polite)',
    category: 'Greetings',
  ),
  VocabItem(
    id: 'greet_thanks',
    hangul: '감사합니다',
    romanization: 'gamsahamnida',
    english: 'Thank you (formal)',
    category: 'Greetings',
  ),
  VocabItem(
    id: 'greet_sorry',
    hangul: '죄송합니다',
    romanization: 'joesonghamnida',
    english: 'I am sorry (formal)',
    category: 'Greetings',
  ),
  VocabItem(
    id: 'greet_goodbye',
    hangul: '안녕히 가세요',
    romanization: 'annyeonghi gaseyo',
    english: 'Goodbye (to someone leaving)',
    category: 'Greetings',
  ),
  VocabItem(
    id: 'basics_yes',
    hangul: '네',
    romanization: 'ne',
    english: 'Yes',
    category: 'Basics',
  ),
  VocabItem(
    id: 'basics_no',
    hangul: '아니요',
    romanization: 'aniyo',
    english: 'No',
    category: 'Basics',
  ),
  VocabItem(
    id: 'basics_please',
    hangul: '주세요',
    romanization: 'juseyo',
    english: 'Please give me',
    category: 'Basics',
  ),
  VocabItem(
    id: 'basics_excuse_me',
    hangul: '저기요',
    romanization: 'jeogiyo',
    english: 'Excuse me',
    category: 'Basics',
  ),
  VocabItem(
    id: 'daily_delicious',
    hangul: '맛있어요',
    romanization: 'masisseoyo',
    english: 'It is delicious',
    category: 'Daily',
  ),
  VocabItem(
    id: 'daily_water',
    hangul: '물 주세요',
    romanization: 'mul juseyo',
    english: 'Water, please',
    category: 'Daily',
  ),
  VocabItem(
    id: 'daily_how_much',
    hangul: '얼마예요?',
    romanization: 'eolmayeyo?',
    english: 'How much is it?',
    category: 'Daily',
  ),
  VocabItem(
    id: 'daily_good',
    hangul: '좋아요',
    romanization: 'joayo',
    english: 'Good / I like it',
    category: 'Daily',
  ),
];
