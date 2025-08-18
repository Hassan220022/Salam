/// Entity representing a page in the Mushaf (Quran book format)
class MushafPage {
  final int pageNumber;
  final List<MushafVerse> verses;
  final int startSurah;
  final int endSurah;
  final int startVerse;
  final int endVerse;
  final int? juzNumber;
  final int? hizbNumber;
  final int? hizbQuarter;

  const MushafPage({
    required this.pageNumber,
    required this.verses,
    required this.startSurah,
    required this.endSurah,
    required this.startVerse,
    required this.endVerse,
    this.juzNumber,
    this.hizbNumber,
    this.hizbQuarter,
  });

  /// Check if this page contains a specific verse
  bool containsVerse(int surahNumber, int verseNumber) {
    return verses.any((v) => v.surahNumber == surahNumber && v.verseNumber == verseNumber);
  }

  /// Get the total number of verses on this page
  int get verseCount => verses.length;

  /// Check if this page starts a new Juz
  bool get startsNewJuz => juzNumber != null && verses.first.isFirstVerseInJuz;

  /// Check if this page starts a new Surah
  bool get startsNewSurah => verses.any((v) => v.verseNumber == 1);
}

/// Entity representing a verse within a Mushaf page
class MushafVerse {
  final int surahNumber;
  final String surahName;
  final int verseNumber;
  final String arabicText;
  final bool isFirstVerseInSurah;
  final bool isFirstVerseInJuz;
  final bool isBasmallah;

  const MushafVerse({
    required this.surahNumber,
    required this.surahName,
    required this.verseNumber,
    required this.arabicText,
    this.isFirstVerseInSurah = false,
    this.isFirstVerseInJuz = false,
    this.isBasmallah = false,
  });

  /// Get the verse key in format "surah:verse"
  String get verseKey => '$surahNumber:$verseNumber';
}