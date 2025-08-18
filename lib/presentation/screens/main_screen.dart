import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/preference_settings_provider.dart';
import '../providers/enhanced_theme_provider.dart';
import '../widgets/modern_bottom_nav.dart';
import '../widgets/glassmorphic_container.dart';
import 'bookmark.dart';
import 'surah_list.dart';
import 'prayer.dart';
import 'settings_screen.dart';
import 'islamic_ai_assistant_screen.dart';
import '../../core/utils/route_observer.dart';
import '../widgets/lazy_indexed_stack.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with RouteAware {
  int _selectedIndex = 0;

  // List of screens for navigation
  final List<Widget> _screens = [
    const SurahListScreen(),
    const BookmarkScreen(),
    const PrayerTimesWidget(),
    const IslamicAIAssistantScreen(),
    const SettingsScreen(),
  ];

  final List<String> _titles = [
    'Holy Quran',
    'Bookmarks',
    'Prayers',
    'AI Assistant',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Handle bottom navigation item tap
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PreferenceSettingsProvider, EnhancedThemeProvider>(
      builder: (context, prefProvider, themeProvider, child) {
        final isDarkTheme = themeProvider.isDarkTheme(context);
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          extendBody: true,
          appBar: GlassmorphicAppBar(
            title: _titles[_selectedIndex],
            leading: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Image.asset(
                isDarkTheme
                    ? 'assets/icon_quran_white.png'
                    : 'assets/icon_quran.png',
                width: 28.0,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isDarkTheme ? Icons.light_mode : Icons.dark_mode,
                  color: colorScheme.onSurface,
                ),
                onPressed: () {
                  final newMode =
                      isDarkTheme ? ThemeMode.light : ThemeMode.dark;
                  themeProvider.setThemeMode(newMode);
                },
              ),
            ],
          ),
          body: LazyIndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),
          bottomNavigationBar: FloatingBottomNavBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              FloatingNavItem(
                icon: Icons.menu_book_outlined,
                activeIcon: Icons.menu_book_rounded,
                label: 'Quran',
              ),
              FloatingNavItem(
                icon: Icons.bookmark_outline_rounded,
                activeIcon: Icons.bookmark_rounded,
                label: 'Bookmarks',
              ),
              FloatingNavItem(
                icon: Icons.access_time,
                activeIcon: Icons.access_time_filled,
                label: 'Prayers',
              ),
              FloatingNavItem(
                icon: Icons.auto_awesome_outlined,
                activeIcon: Icons.auto_awesome_rounded,
                label: 'Assistant',
              ),
              FloatingNavItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
