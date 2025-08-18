/// Mushaf page data mapping
/// This provides the verse ranges for each page in the standard Mushaf (604 pages)
/// Format: pageNumber: {'start': [surah, verse], 'end': [surah, verse]}
const Map<int, Map<String, List<int>>> mushafPageData = {
  1: {'start': [1, 1], 'end': [1, 7]},
  2: {'start': [2, 1], 'end': [2, 5]},
  3: {'start': [2, 6], 'end': [2, 16]},
  4: {'start': [2, 17], 'end': [2, 24]},
  5: {'start': [2, 25], 'end': [2, 29]},
  6: {'start': [2, 30], 'end': [2, 37]},
  7: {'start': [2, 38], 'end': [2, 48]},
  8: {'start': [2, 49], 'end': [2, 57]},
  9: {'start': [2, 58], 'end': [2, 61]},
  10: {'start': [2, 62], 'end': [2, 69]},
  11: {'start': [2, 70], 'end': [2, 76]},
  12: {'start': [2, 77], 'end': [2, 83]},
  13: {'start': [2, 84], 'end': [2, 88]},
  14: {'start': [2, 89], 'end': [2, 93]},
  15: {'start': [2, 94], 'end': [2, 101]},
  16: {'start': [2, 102], 'end': [2, 105]},
  17: {'start': [2, 106], 'end': [2, 112]},
  18: {'start': [2, 113], 'end': [2, 119]},
  19: {'start': [2, 120], 'end': [2, 126]},
  20: {'start': [2, 127], 'end': [2, 134]},
  21: {'start': [2, 135], 'end': [2, 141]},
  22: {'start': [2, 142], 'end': [2, 145]},
  // Add more pages as needed...
  // For demo purposes, adding a few more pages
  23: {'start': [2, 146], 'end': [2, 153]},
  24: {'start': [2, 154], 'end': [2, 163]},
  25: {'start': [2, 164], 'end': [2, 169]},
  26: {'start': [2, 170], 'end': [2, 176]},
  27: {'start': [2, 177], 'end': [2, 181]},
  28: {'start': [2, 182], 'end': [2, 187]},
  29: {'start': [2, 188], 'end': [2, 195]},
  30: {'start': [2, 196], 'end': [2, 202]},
  // ... Continue for all 604 pages
  // For now, we'll simulate having data for selected pages
  50: {'start': [3, 1], 'end': [3, 9]},
  100: {'start': [4, 148], 'end': [4, 154]},
  200: {'start': [7, 147], 'end': [7, 156]},
  300: {'start': [15, 1], 'end': [15, 49]},
  400: {'start': [23, 1], 'end': [23, 28]},
  500: {'start': [37, 145], 'end': [37, 182]},
  604: {'start': [114, 1], 'end': [114, 6]},
};

/// Juz data mapping
/// Format: juzNumber: {'startPage': pageNumber, 'endPage': pageNumber}
const Map<int, Map<String, int>> juzData = {
  1: {'startPage': 1, 'endPage': 21},
  2: {'startPage': 22, 'endPage': 41},
  3: {'startPage': 42, 'endPage': 62},
  4: {'startPage': 63, 'endPage': 81},
  5: {'startPage': 82, 'endPage': 101},
  6: {'startPage': 102, 'endPage': 121},
  7: {'startPage': 122, 'endPage': 141},
  8: {'startPage': 142, 'endPage': 161},
  9: {'startPage': 162, 'endPage': 181},
  10: {'startPage': 182, 'endPage': 201},
  11: {'startPage': 202, 'endPage': 221},
  12: {'startPage': 222, 'endPage': 241},
  13: {'startPage': 242, 'endPage': 261},
  14: {'startPage': 262, 'endPage': 281},
  15: {'startPage': 282, 'endPage': 301},
  16: {'startPage': 302, 'endPage': 321},
  17: {'startPage': 322, 'endPage': 341},
  18: {'startPage': 342, 'endPage': 361},
  19: {'startPage': 362, 'endPage': 381},
  20: {'startPage': 382, 'endPage': 401},
  21: {'startPage': 402, 'endPage': 421},
  22: {'startPage': 422, 'endPage': 441},
  23: {'startPage': 442, 'endPage': 461},
  24: {'startPage': 462, 'endPage': 481},
  25: {'startPage': 482, 'endPage': 501},
  26: {'startPage': 502, 'endPage': 521},
  27: {'startPage': 522, 'endPage': 541},
  28: {'startPage': 542, 'endPage': 561},
  29: {'startPage': 562, 'endPage': 581},
  30: {'startPage': 582, 'endPage': 604},
};

/// Helper function to get all pages that contain verses from a specific surah
List<int> getPagesForSurah(int surahNumber) {
  List<int> pages = [];
  mushafPageData.forEach((page, data) {
    int startSurah = data['start']![0];
    int endSurah = data['end']![0];
    if (surahNumber >= startSurah && surahNumber <= endSurah) {
      pages.add(page);
    }
  });
  return pages;
}

/// Helper function to get the page number for a specific verse
int? getPageForVerse(int surahNumber, int verseNumber) {
  for (var entry in mushafPageData.entries) {
    int page = entry.key;
    var data = entry.value;
    
    int startSurah = data['start']![0];
    int startVerse = data['start']![1];
    int endSurah = data['end']![0];
    int endVerse = data['end']![1];
    
    // Check if the verse is within this page's range
    if (surahNumber == startSurah && surahNumber == endSurah) {
      // Same surah on both start and end
      if (verseNumber >= startVerse && verseNumber <= endVerse) {
        return page;
      }
    } else if (surahNumber == startSurah) {
      // Verse is in the starting surah
      if (verseNumber >= startVerse) {
        return page;
      }
    } else if (surahNumber == endSurah) {
      // Verse is in the ending surah
      if (verseNumber <= endVerse) {
        return page;
      }
    } else if (surahNumber > startSurah && surahNumber < endSurah) {
      // Verse is in a surah between start and end
      return page;
    }
  }
  return null;
}

/// Get the Juz number for a given page
int? getJuzForPage(int pageNumber) {
  for (var entry in juzData.entries) {
    int juz = entry.key;
    var data = entry.value;
    if (pageNumber >= data['startPage']! && pageNumber <= data['endPage']!) {
      return juz;
    }
  }
  return null;
}