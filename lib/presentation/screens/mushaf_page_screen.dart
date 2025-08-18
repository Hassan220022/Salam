import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../data/mushaf_page_data.dart';
import '../providers/preference_settings_provider.dart';
import '../providers/surah_provider.dart';
import '../providers/enhanced_theme_provider.dart';
import '../widgets/arabic_text_widget.dart';

class MushafPageScreen extends StatefulWidget {
  const MushafPageScreen({Key? key}) : super(key: key);

  @override
  _MushafPageScreenState createState() => _MushafPageScreenState();
}

class _MushafPageScreenState extends State<MushafPageScreen> {
  final ScrollController _scrollController = ScrollController();
  List<MushafPage> _pages = [];
  bool _isLoading = true;
  bool _isError = false;
  int _currentPage = 1;
  final int _totalPages = 604;

  @override
  void initState() {
    super.initState();
    _loadPages();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Update current page based on scroll position
    if (_pages.isNotEmpty) {
      final screenHeight = MediaQuery.of(context).size.height;
      final scrollPosition = _scrollController.offset;
      final estimatedPage = (scrollPosition / screenHeight).round() + 1;
      
      if (estimatedPage != _currentPage && estimatedPage <= _pages.length) {
        setState(() {
          _currentPage = estimatedPage;
        });
      }
    }
  }

  Future<void> _loadPages() async {
    try {
      setState(() {
        _isLoading = true;
        _isError = false;
      });

      final surahProvider = context.read<SurahProvider>();

      // Load all surahs if not already loaded
      if (surahProvider.surahs.isEmpty) {
        await surahProvider.loadAllSurahs();
      }

      // Build pages from the available data
      List<MushafPage> pages = [];
      
      // For demonstration, we'll create pages based on available data
      // In a real implementation, you would load complete page data
      for (var pageEntry in mushafPageData.entries) {
        final pageNumber = pageEntry.key;
        final pageData = pageEntry.value;
        
        List<MushafVerse> pageVerses = [];
        
        final startSurah = pageData['start']![0];
        final startVerse = pageData['start']![1];
        final endSurah = pageData['end']![0];
        final endVerse = pageData['end']![1];
        
        // Collect verses for this page
        for (int s = startSurah; s <= endSurah; s++) {
          final surah = surahProvider.getSurahByNumber(s);
          if (surah != null) {
            for (var verse in surah.verses) {
              bool shouldInclude = false;
              
              if (s == startSurah && s == endSurah) {
                // Same surah on both start and end
                shouldInclude = verse.number >= startVerse && verse.number <= endVerse;
              } else if (s == startSurah) {
                // Starting surah
                shouldInclude = verse.number >= startVerse;
              } else if (s == endSurah) {
                // Ending surah
                shouldInclude = verse.number <= endVerse;
              } else {
                // Middle surah
                shouldInclude = true;
              }
              
              if (shouldInclude) {
                pageVerses.add(MushafVerse(
                  surahNumber: s,
                  surahName: surah.name,
                  verseNumber: verse.number,
                  arabicText: verse.arabicText,
                  isFirstVerseInSurah: verse.number == 1,
                  isBasmallah: verse.arabicText.contains('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ'),
                ));
              }
            }
          }
        }
        
        if (pageVerses.isNotEmpty) {
          pages.add(MushafPage(
            pageNumber: pageNumber,
            verses: pageVerses,
            startSurah: startSurah,
            endSurah: endSurah,
            startVerse: startVerse,
            endVerse: endVerse,
            juzNumber: getJuzForPage(pageNumber),
          ));
        }
      }
      
      // Sort pages by page number
      pages.sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
      
      setState(() {
        _pages = pages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<EnhancedThemeProvider>();
    final isDarkMode = themeProvider.isDarkMode;
    final theme = Theme.of(context);
    final settingsProvider = context.watch<PreferenceSettingsProvider>();

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : const Color(0xFFF5F5DC),
      appBar: AppBar(
        title: Text(
          'المصحف الشريف',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 24,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : const Color(0xFFF5F5DC),
        elevation: 0,
        actions: [
          // Page indicator
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'صفحة $_currentPage من $_totalPages',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16,
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _buildNavigationButtons(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_isError || _pages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'فشل تحميل الصفحات',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPages,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _pages.length,
      itemBuilder: (context, index) {
        return _buildPageView(_pages[index]);
      },
    );
  }

  Widget _buildPageView(MushafPage page) {
    final themeProvider = context.watch<EnhancedThemeProvider>();
    final isDarkMode = themeProvider.isDarkMode;
    final settingsProvider = context.watch<PreferenceSettingsProvider>();
    
    return Container(
      height: MediaQuery.of(context).size.height - AppBar().preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black : const Color(0xFFF5F5DC),
        border: Border(
          bottom: BorderSide(
            color: isDarkMode ? Colors.grey[800]! : Colors.brown[200]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Page header with decorative elements
          if (page.startsNewJuz && page.juzNumber != null)
            _buildJuzHeader(page.juzNumber!),
          
          // Main content area
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var verse in page.verses) ...[
                    if (verse.isFirstVerseInSurah)
                      _buildSurahHeader(verse.surahName, verse.surahNumber),
                    
                    if (verse.isBasmallah && verse.surahNumber != 1)
                      _buildBasmallah(),
                    
                    if (!verse.isBasmallah)
                      _buildVerse(verse, settingsProvider, isDarkMode),
                  ],
                ],
              ),
            ),
          ),
          
          // Page footer with page number
          _buildPageFooter(page.pageNumber),
        ],
      ),
    );
  }

  Widget _buildJuzHeader(int juzNumber) {
    final isDarkMode = context.watch<EnhancedThemeProvider>().isDarkMode;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      decoration: BoxDecoration(
        border: Border.all(
          color: isDarkMode ? Colors.green[700]! : Colors.green[800]!,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'الجزء $juzNumber',
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.green[400] : Colors.green[800],
        ),
      ),
    );
  }

  Widget _buildSurahHeader(String surahName, int surahNumber) {
    final isDarkMode = context.watch<EnhancedThemeProvider>().isDarkMode;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[900] : Colors.brown[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.brown[300]!,
        ),
      ),
      child: Text(
        'سورة $surahName',
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.brown[900],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildBasmallah() {
    final isDarkMode = context.watch<EnhancedThemeProvider>().isDarkMode;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 24,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildVerse(MushafVerse verse, PreferenceSettingsProvider settings, bool isDarkMode) {
    final arabicFontSize = settings.arabicFontSize;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verse text
          Expanded(
            child: Text(
              verse.arabicText,
              style: TextStyle(
                fontFamily: settings.arabicFont,
                fontSize: arabicFontSize,
                height: 2.0,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.justify,
              textDirection: TextDirection.rtl,
            ),
          ),
          // Verse number in decorative circle
          Container(
            margin: const EdgeInsets.only(left: 8),
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isDarkMode ? Colors.green[400]! : Colors.green[700]!,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                _convertToArabicNumber(verse.verseNumber),
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.green[400] : Colors.green[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageFooter(int pageNumber) {
    final isDarkMode = context.watch<EnhancedThemeProvider>().isDarkMode;
    
    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: Text(
        _convertToArabicNumber(pageNumber),
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 18,
          color: isDarkMode ? Colors.white54 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Go to page button
        FloatingActionButton(
          mini: true,
          onPressed: _showPageNavigationDialog,
          child: const Icon(Icons.dialpad),
          heroTag: 'goToPage',
        ),
        const SizedBox(height: 8),
        // Previous page
        FloatingActionButton(
          mini: true,
          onPressed: _currentPage > 1 ? _goToPreviousPage : null,
          backgroundColor: _currentPage > 1 ? null : Colors.grey,
          child: const Icon(Icons.arrow_upward),
          heroTag: 'prevPage',
        ),
        const SizedBox(height: 8),
        // Next page
        FloatingActionButton(
          mini: true,
          onPressed: _currentPage < _totalPages ? _goToNextPage : null,
          backgroundColor: _currentPage < _totalPages ? null : Colors.grey,
          child: const Icon(Icons.arrow_downward),
          heroTag: 'nextPage',
        ),
      ],
    );
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      final targetIndex = _pages.indexWhere((p) => p.pageNumber == _currentPage - 1);
      if (targetIndex != -1) {
        _scrollToPage(targetIndex);
      }
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      final targetIndex = _pages.indexWhere((p) => p.pageNumber == _currentPage + 1);
      if (targetIndex != -1) {
        _scrollToPage(targetIndex);
      }
    }
  }

  void _scrollToPage(int pageIndex) {
    final screenHeight = MediaQuery.of(context).size.height - AppBar().preferredSize.height;
    _scrollController.animateTo(
      pageIndex * screenHeight,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _showPageNavigationDialog() {
    final TextEditingController pageController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الذهاب إلى صفحة'),
        content: TextField(
          controller: pageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'أدخل رقم الصفحة (1-$_totalPages)',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final pageNumber = int.tryParse(pageController.text);
              if (pageNumber != null && pageNumber >= 1 && pageNumber <= _totalPages) {
                Navigator.pop(context);
                final targetIndex = _pages.indexWhere((p) => p.pageNumber == pageNumber);
                if (targetIndex != -1) {
                  _scrollToPage(targetIndex);
                }
              }
            },
            child: const Text('انتقال'),
          ),
        ],
      ),
    );
  }

  String _convertToArabicNumber(int number) {
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) => arabicNumbers[int.parse(digit)]).join();
  }
}