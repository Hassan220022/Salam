import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:provider/provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/animated_search_bar.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/surah_list_item.dart';
import '../providers/surah_provider.dart';
import '../../domain/entities/surah_entity.dart';
import '../../core/utils/performance_monitor.dart';

class EnhancedSearchScreen extends StatefulWidget {
  const EnhancedSearchScreen({Key? key}) : super(key: key);

  @override
  State<EnhancedSearchScreen> createState() => _EnhancedSearchScreenState();
}

class _EnhancedSearchScreenState extends State<EnhancedSearchScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final Debouncer _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 300));
  
  List<SearchResult> _searchResults = [];
  List<String> _recentSearches = [];
  bool _isLoading = false;
  bool _isListening = false;
  String _searchQuery = '';
  SearchFilter _currentFilter = SearchFilter.all;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _animationController.forward();
    _initializeSpeech();
    _loadRecentSearches();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _searchDebouncer.cancel();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    try {
      await _speechToText.initialize();
    } catch (e) {
      // Speech recognition not available
    }
  }

  Future<void> _loadRecentSearches() async {
    // Load from SharedPreferences in real implementation
    setState(() {
      _recentSearches = [
        'Al-Fatiha',
        'Prayer',
        'Patience',
        'Mercy',
        'Paradise',
      ];
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _searchQuery = '';
      });
      return;
    }

    _searchDebouncer.run(() async {
      setState(() {
        _isLoading = true;
        _searchQuery = query;
      });

      // Simulate search with delay
      await Future.delayed(const Duration(milliseconds: 500));

      final surahProvider = context.read<SurahProvider>();
      final results = <SearchResult>[];

      // Search in Surahs
      for (final surah in surahProvider.surahs) {
        if (_matchesQuery(surah.englishName, query) ||
            _matchesQuery(surah.name, query) ||
            _matchesQuery(surah.englishNameTranslation, query)) {
          results.add(SearchResult(
            type: SearchResultType.surah,
            title: surah.englishName,
            subtitle: surah.englishNameTranslation,
            arabicTitle: surah.name,
            surah: surah,
          ));
        }

        // Search in verses (limited for demo)
        if (results.length < 20) {
          for (final verse in surah.verses.take(5)) {
            if (_matchesQuery(verse.arabicText, query)) {
              results.add(SearchResult(
                type: SearchResultType.verse,
                title: 'Surah ${surah.englishName} - Verse ${verse.numberInSurah}',
                subtitle: verse.arabicText.substring(0, 50) + '...',
                surah: surah,
                verseNumber: verse.numberInSurah,
              ));
            }
          }
        }
      }

      // Apply filter
      final filteredResults = _applyFilter(results);

      setState(() {
        _searchResults = filteredResults;
        _isLoading = false;
      });
    });
  }

  bool _matchesQuery(String text, String query) {
    return text.toLowerCase().contains(query.toLowerCase());
  }

  List<SearchResult> _applyFilter(List<SearchResult> results) {
    switch (_currentFilter) {
      case SearchFilter.surah:
        return results.where((r) => r.type == SearchResultType.surah).toList();
      case SearchFilter.verse:
        return results.where((r) => r.type == SearchResultType.verse).toList();
      case SearchFilter.all:
      default:
        return results;
    }
  }

  Future<void> _startListening() async {
    if (!_speechToText.isAvailable) {
      _showSnackBar('Speech recognition not available');
      return;
    }

    setState(() => _isListening = true);

    await _speechToText.listen(
      onResult: (result) {
        setState(() {
          _searchController.text = result.recognizedWords;
        });
        _performSearch(result.recognizedWords);
      },
      listenMode: ListenMode.search,
    );
  }

  Future<void> _stopListening() async {
    await _speechToText.stop();
    setState(() => _isListening = false);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: AnimatedSearchBar(
          controller: _searchController,
          onChanged: _performSearch,
          onVoiceSearch: _isListening ? _stopListening : _startListening,
          hintText: 'Search Quran, Surahs, Topics...',
        ),
      ),
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: Column(
              children: [
                // Search Filters
                _buildSearchFilters(),

                // Search Results or Suggestions
                Expanded(
                  child: _searchQuery.isEmpty
                      ? _buildSearchSuggestions()
                      : _buildSearchResults(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchFilters() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(
            label: 'All',
            filter: SearchFilter.all,
            icon: Icons.all_inclusive,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Surahs',
            filter: SearchFilter.surah,
            icon: Icons.menu_book,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Verses',
            filter: SearchFilter.verse,
            icon: Icons.format_quote,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Topics',
            filter: SearchFilter.topic,
            icon: Icons.topic,
          ),
        ],
      ),
    ).animate()
        .fadeIn(duration: 400.ms)
        .slideX(begin: -0.1, end: 0, duration: 400.ms);
  }

  Widget _buildFilterChip({
    required String label,
    required SearchFilter filter,
    required IconData icon,
  }) {
    final isSelected = _currentFilter == filter;
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _currentFilter = filter;
          if (_searchQuery.isNotEmpty) {
            _performSearch(_searchQuery);
          }
        });
      },
      selectedColor: colorScheme.primary,
      checkmarkColor: colorScheme.onPrimary,
    );
  }

  Widget _buildSearchSuggestions() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches
        if (_recentSearches.isNotEmpty) ...[
          Text(
            'Recent Searches',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((search) {
              return GlassmorphicContainer(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                borderRadius: 20,
                child: InkWell(
                  onTap: () {
                    _searchController.text = search;
                    _performSearch(search);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(search),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],

        // Popular Topics
        Text(
          'Popular Topics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ..._buildTopicSuggestions(),
      ],
    );
  }

  List<Widget> _buildTopicSuggestions() {
    final topics = [
      {'title': 'Prayer', 'icon': Icons.access_time, 'color': Colors.blue},
      {'title': 'Patience', 'icon': Icons.hourglass_empty, 'color': Colors.green},
      {'title': 'Charity', 'icon': Icons.volunteer_activism, 'color': Colors.orange},
      {'title': 'Faith', 'icon': Icons.favorite, 'color': Colors.red},
      {'title': 'Wisdom', 'icon': Icons.psychology, 'color': Colors.purple},
      {'title': 'Gratitude', 'icon': Icons.mood, 'color': Colors.amber},
    ];

    return topics.map((topic) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GlassmorphicCard(
          onTap: () {
            _searchController.text = topic['title'] as String;
            _performSearch(topic['title'] as String);
          },
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (topic['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  topic['icon'] as IconData,
                  color: topic['color'] as Color,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                topic['title'] as String,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return ShimmerListBuilder(
        itemCount: 5,
        itemBuilder: (context, index) => const ShimmerSurahListItem(),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No results found for "$_searchQuery"',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching with different keywords',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return _buildSearchResultItem(result, index);
      },
    );
  }

  Widget _buildSearchResultItem(SearchResult result, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      onTap: () {
        // Navigate to result
        Navigator.pop(context, result);
      },
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: result.type == SearchResultType.surah
                  ? colorScheme.primary.withOpacity(0.1)
                  : colorScheme.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              result.type == SearchResultType.surah
                  ? Icons.menu_book
                  : Icons.format_quote,
              color: result.type == SearchResultType.surah
                  ? colorScheme.primary
                  : colorScheme.secondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (result.arabicTitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    result.arabicTitle!,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontFamily: 'Amiri',
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
                if (result.subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    result.subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
        ],
      ),
    ).animate()
        .fadeIn(
          delay: (50 * index).ms,
          duration: 400.ms,
        )
        .slideX(
          begin: 0.1,
          end: 0,
          delay: (50 * index).ms,
          duration: 400.ms,
        );
  }
}

enum SearchFilter { all, surah, verse, topic }

enum SearchResultType { surah, verse, topic }

class SearchResult {
  final SearchResultType type;
  final String title;
  final String? subtitle;
  final String? arabicTitle;
  final Surah? surah;
  final int? verseNumber;

  SearchResult({
    required this.type,
    required this.title,
    this.subtitle,
    this.arabicTitle,
    this.surah,
    this.verseNumber,
  });
}