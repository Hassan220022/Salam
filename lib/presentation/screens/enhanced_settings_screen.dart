import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/neumorphic_button.dart';
import '../widgets/accessible_widget.dart';
import '../providers/enhanced_theme_provider.dart';
import '../providers/preference_settings_provider.dart';
import '../../core/utils/app_theme.dart';

class EnhancedSettingsScreen extends StatefulWidget {
  const EnhancedSettingsScreen({Key? key}) : super(key: key);

  @override
  State<EnhancedSettingsScreen> createState() => _EnhancedSettingsScreenState();
}

class _EnhancedSettingsScreenState extends State<EnhancedSettingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ScreenReaderService _screenReader = ScreenReaderService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _screenReader.initialize();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.palette), text: 'Theme'),
            Tab(icon: Icon(Icons.text_fields), text: 'Reading'),
            Tab(icon: Icon(Icons.accessibility), text: 'Accessibility'),
            Tab(icon: Icon(Icons.tune), text: 'Advanced'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildThemeSettings(),
          _buildReadingSettings(),
          _buildAccessibilitySettings(),
          _buildAdvancedSettings(),
        ],
      ),
    );
  }

  Widget _buildThemeSettings() {
    return Consumer<EnhancedThemeProvider>(
      builder: (context, themeProvider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader('Theme Mode'),
            _buildThemeModeSelector(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Theme Style'),
            _buildThemeStyleGrid(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Quick Presets'),
            _buildThemePresets(themeProvider),
          ],
        );
      },
    );
  }

  Widget _buildReadingSettings() {
    return Consumer2<EnhancedThemeProvider, PreferenceSettingsProvider>(
      builder: (context, themeProvider, prefProvider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader('Arabic Font'),
            _buildArabicFontSelector(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Font Size'),
            _buildFontSizeSlider(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Reading Mode'),
            _buildReadingModeSelector(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Display Options'),
            _buildDisplayOptions(prefProvider),
          ],
        );
      },
    );
  }

  Widget _buildAccessibilitySettings() {
    return Consumer<EnhancedThemeProvider>(
      builder: (context, themeProvider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader('Visual Accessibility'),
            _buildVisualAccessibilityOptions(themeProvider),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Audio Accessibility'),
            _buildAudioAccessibilityOptions(),
            const SizedBox(height: 24),
            
            _buildSectionHeader('Motor Accessibility'),
            _buildMotorAccessibilityOptions(themeProvider),
            const SizedBox(height: 24),
            
            _buildAccessibilityPresets(themeProvider),
          ],
        );
      },
    );
  }

  Widget _buildAdvancedSettings() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Performance'),
        _buildPerformanceOptions(),
        const SizedBox(height: 24),
        
        _buildSectionHeader('Data & Storage'),
        _buildDataStorageOptions(),
        const SizedBox(height: 24),
        
        _buildSectionHeader('Developer Options'),
        _buildDeveloperOptions(),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ).animate()
          .fadeIn(duration: 400.ms)
          .slideX(begin: -0.1, end: 0, duration: 400.ms),
    );
  }

  Widget _buildThemeModeSelector(EnhancedThemeProvider themeProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildRadioOption(
            title: 'Light Mode',
            subtitle: 'Classic light theme',
            value: ThemeMode.light,
            groupValue: themeProvider.themeMode,
            onChanged: (value) => themeProvider.setThemeMode(value!),
            icon: Icons.light_mode,
          ),
          _buildRadioOption(
            title: 'Dark Mode',
            subtitle: 'Easy on the eyes',
            value: ThemeMode.dark,
            groupValue: themeProvider.themeMode,
            onChanged: (value) => themeProvider.setThemeMode(value!),
            icon: Icons.dark_mode,
          ),
          _buildRadioOption(
            title: 'System',
            subtitle: 'Follow system theme',
            value: ThemeMode.system,
            groupValue: themeProvider.themeMode,
            onChanged: (value) => themeProvider.setThemeMode(value!),
            icon: Icons.settings_brightness,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeStyleGrid(EnhancedThemeProvider themeProvider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: AppThemeStyle.values.length,
      itemBuilder: (context, index) {
        final style = AppThemeStyle.values[index];
        final isSelected = themeProvider.themeStyle == style;
        
        return GlassmorphicCard(
          onTap: () => themeProvider.setThemeStyle(style),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: style.primaryColor,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 3,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                style.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ],
          ),
        ).animate()
            .scale(
              delay: (50 * index).ms,
              duration: 400.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }

  Widget _buildThemePresets(EnhancedThemeProvider themeProvider) {
    return Row(
      children: [
        Expanded(
          child: NeumorphicButton(
            onPressed: () => themeProvider.applyIslamicPreset(),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Text('Islamic'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeumorphicButton(
            onPressed: () => themeProvider.applyElegantPreset(),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Text('Elegant'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeumorphicButton(
            onPressed: () => themeProvider.applyModernPreset(),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Text('Modern'),
          ),
        ),
      ],
    );
  }

  Widget _buildArabicFontSelector(EnhancedThemeProvider themeProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: ArabicFontFamily.values.map((font) {
          return _buildRadioOption(
            title: font.displayName,
            subtitle: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            value: font,
            groupValue: themeProvider.arabicFont,
            onChanged: (value) => themeProvider.setArabicFont(value!),
            subtitleStyle: TextStyle(
              fontFamily: font.fontFamily,
              fontSize: 16,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFontSizeSlider(EnhancedThemeProvider themeProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('General Font Size'),
              Text(
                '${(themeProvider.fontScale * 100).toInt()}%',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Slider(
            value: themeProvider.fontScale,
            min: 0.7,
            max: 2.0,
            divisions: 13,
            onChanged: (value) => themeProvider.setFontScale(value),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Arabic Font Size'),
              Text(
                '${themeProvider.arabicFontSize.toInt()}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Slider(
            value: themeProvider.arabicFontSize,
            min: 14,
            max: 32,
            divisions: 18,
            onChanged: (value) => themeProvider.setArabicFontSize(value),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingModeSelector(EnhancedThemeProvider themeProvider) {
    return Column(
      children: ReadingMode.values.map((mode) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlassmorphicCard(
            onTap: () => themeProvider.setReadingMode(mode),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Radio<ReadingMode>(
                  value: mode,
                  groupValue: themeProvider.readingMode,
                  onChanged: (value) => themeProvider.setReadingMode(value!),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.displayName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _getReadingModeDescription(mode),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDisplayOptions(PreferenceSettingsProvider prefProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'Show Translation',
            subtitle: 'Display translation below Arabic text',
            value: prefProvider.showTranslation,
            onChanged: (value) => prefProvider.toggleShowTranslation(),
            icon: Icons.translate,
          ),
          _buildSwitchOption(
            title: 'Show Transliteration',
            subtitle: 'Display phonetic transliteration',
            value: prefProvider.showTransliteration,
            onChanged: (value) => prefProvider.toggleShowTransliteration(),
            icon: Icons.abc,
          ),
          _buildSwitchOption(
            title: 'Show Verse Numbers',
            subtitle: 'Display verse numbers in text',
            value: true, // Default true
            onChanged: (value) {},
            icon: Icons.numbers,
          ),
        ],
      ),
    );
  }

  Widget _buildVisualAccessibilityOptions(EnhancedThemeProvider themeProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'High Contrast',
            subtitle: 'Increase color contrast for better visibility',
            value: themeProvider.isHighContrast,
            onChanged: (value) => themeProvider.setHighContrast(value),
            icon: Icons.contrast,
          ),
          _buildSwitchOption(
            title: 'Reduce Animations',
            subtitle: 'Minimize motion for comfort',
            value: themeProvider.reduceAnimations,
            onChanged: (value) => themeProvider.setReduceAnimations(value),
            icon: Icons.animation,
          ),
          _buildSwitchOption(
            title: 'Large Touch Targets',
            subtitle: 'Increase button sizes',
            value: false, // Would need to implement
            onChanged: (value) {},
            icon: Icons.touch_app,
          ),
        ],
      ),
    );
  }

  Widget _buildAudioAccessibilityOptions() {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'Screen Reader',
            subtitle: 'Read content aloud',
            value: false, // Would need to implement
            onChanged: (value) {},
            icon: Icons.record_voice_over,
          ),
          _buildSwitchOption(
            title: 'Audio Descriptions',
            subtitle: 'Describe UI changes',
            value: false, // Would need to implement
            onChanged: (value) {},
            icon: Icons.description,
          ),
          _buildSwitchOption(
            title: 'Sound Effects',
            subtitle: 'Play sounds for actions',
            value: true,
            onChanged: (value) {},
            icon: Icons.volume_up,
          ),
        ],
      ),
    );
  }

  Widget _buildMotorAccessibilityOptions(EnhancedThemeProvider themeProvider) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'Haptic Feedback',
            subtitle: 'Vibration for touch interactions',
            value: themeProvider.enableHaptics,
            onChanged: (value) => themeProvider.setEnableHaptics(value),
            icon: Icons.vibration,
          ),
          _buildSwitchOption(
            title: 'Voice Control',
            subtitle: 'Control app with voice commands',
            value: false, // Would need to implement
            onChanged: (value) {},
            icon: Icons.mic,
          ),
          _buildSwitchOption(
            title: 'Gesture Navigation',
            subtitle: 'Navigate with swipe gestures',
            value: true,
            onChanged: (value) {},
            icon: Icons.gesture,
          ),
        ],
      ),
    );
  }

  Widget _buildAccessibilityPresets(EnhancedThemeProvider themeProvider) {
    return Column(
      children: [
        _buildSectionHeader('Accessibility Presets'),
        Row(
          children: [
            Expanded(
              child: NeumorphicButton(
                onPressed: () => themeProvider.enableAccessibilityMode(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: const Column(
                  children: [
                    Icon(Icons.accessibility),
                    SizedBox(height: 8),
                    Text('Enable All'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NeumorphicButton(
                onPressed: () => themeProvider.disableAccessibilityMode(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: const Column(
                  children: [
                    Icon(Icons.accessibility_new),
                    SizedBox(height: 8),
                    Text('Reset'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPerformanceOptions() {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'Hardware Acceleration',
            subtitle: 'Use GPU for better performance',
            value: true,
            onChanged: (value) {},
            icon: Icons.speed,
          ),
          _buildSwitchOption(
            title: 'Preload Next Surah',
            subtitle: 'Load next surah in background',
            value: true,
            onChanged: (value) {},
            icon: Icons.download,
          ),
          _buildSwitchOption(
            title: 'Battery Saver',
            subtitle: 'Reduce background activity',
            value: false,
            onChanged: (value) {},
            icon: Icons.battery_saver,
          ),
        ],
      ),
    );
  }

  Widget _buildDataStorageOptions() {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Clear Cache'),
            subtitle: const Text('Free up storage space'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Implement cache clearing
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_done),
            title: const Text('Downloaded Content'),
            subtitle: const Text('Manage offline surahs'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to download manager
            },
          ),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup & Restore'),
            subtitle: const Text('Save your data'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Implement backup/restore
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperOptions() {
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSwitchOption(
            title: 'Debug Mode',
            subtitle: 'Show performance metrics',
            value: false,
            onChanged: (value) {},
            icon: Icons.bug_report,
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: const Text('1.0.0+1'),
            onTap: () {
              // Show version info
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption<T>({
    required String title,
    required String subtitle,
    required T value,
    required T groupValue,
    required ValueChanged<T?> onChanged,
    IconData? icon,
    TextStyle? subtitleStyle,
  }) {
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 24),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: subtitleStyle ?? Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Radio<T>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchOption({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  String _getReadingModeDescription(ReadingMode mode) {
    switch (mode) {
      case ReadingMode.normal:
        return 'Standard reading experience';
      case ReadingMode.night:
        return 'Optimized for low light conditions';
      case ReadingMode.comfort:
        return 'Warm colors for extended reading';
    }
  }
}