import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_container.dart';
import 'neumorphic_button.dart';

enum ReadingViewMode { page, continuous, focused }

class ReadingModeSelector extends StatelessWidget {
  final ReadingViewMode currentMode;
  final ValueChanged<ReadingViewMode> onModeChanged;

  const ReadingModeSelector({
    Key? key,
    required this.currentMode,
    required this.onModeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicContainer(
      padding: const EdgeInsets.all(8),
      borderRadius: 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeButton(
            context,
            mode: ReadingViewMode.page,
            icon: Icons.chrome_reader_mode,
            label: 'Page',
          ),
          const SizedBox(width: 4),
          _buildModeButton(
            context,
            mode: ReadingViewMode.continuous,
            icon: Icons.view_stream,
            label: 'Continuous',
          ),
          const SizedBox(width: 4),
          _buildModeButton(
            context,
            mode: ReadingViewMode.focused,
            icon: Icons.center_focus_strong,
            label: 'Focused',
          ),
        ],
      ),
    ).animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.2, end: 0, duration: 400.ms);
  }

  Widget _buildModeButton(
    BuildContext context, {
    required ReadingViewMode mode,
    required IconData icon,
    required String label,
  }) {
    final isSelected = currentMode == mode;
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: InkWell(
        onTap: () => onModeChanged(mode),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withOpacity(0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.6),
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reading Settings Panel
class ReadingSettingsPanel extends StatefulWidget {
  final double fontSize;
  final ValueChanged<double> onFontSizeChanged;
  final String arabicFont;
  final ValueChanged<String> onArabicFontChanged;
  final bool showTranslation;
  final ValueChanged<bool> onShowTranslationChanged;
  final bool showTransliteration;
  final ValueChanged<bool> onShowTransliterationChanged;

  const ReadingSettingsPanel({
    Key? key,
    required this.fontSize,
    required this.onFontSizeChanged,
    required this.arabicFont,
    required this.onArabicFontChanged,
    required this.showTranslation,
    required this.onShowTranslationChanged,
    required this.showTransliteration,
    required this.onShowTransliterationChanged,
  }) : super(key: key);

  @override
  State<ReadingSettingsPanel> createState() => _ReadingSettingsPanelState();
}

class _ReadingSettingsPanelState extends State<ReadingSettingsPanel> {
  final List<String> _arabicFonts = [
    'Amiri',
    'Scheherazade New',
    'Noto Sans Arabic',
    'Cairo',
    'Tajawal',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.settings,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'Reading Settings',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Font Size Slider
          _buildSettingItem(
            context,
            title: 'Font Size',
            trailing: Text(
              widget.fontSize.toStringAsFixed(0),
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: Slider(
              value: widget.fontSize,
              min: 14,
              max: 32,
              divisions: 18,
              onChanged: widget.onFontSizeChanged,
            ),
          ),

          const SizedBox(height: 16),

          // Arabic Font Selection
          _buildSettingItem(
            context,
            title: 'Arabic Font',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _arabicFonts.map((font) {
                final isSelected = widget.arabicFont == font;
                return ChoiceChip(
                  label: Text(font),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      widget.onArabicFontChanged(font);
                    }
                  },
                  selectedColor: colorScheme.primary.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Toggle Options
          _buildToggleOption(
            context,
            title: 'Show Translation',
            value: widget.showTranslation,
            onChanged: widget.onShowTranslationChanged,
            icon: Icons.translate,
          ),

          const SizedBox(height: 12),

          _buildToggleOption(
            context,
            title: 'Show Transliteration',
            value: widget.showTransliteration,
            onChanged: widget.onShowTransliterationChanged,
            icon: Icons.abc,
          ),
        ],
      ),
    ).animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms);
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildToggleOption(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: value ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.6),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            NeumorphicToggleButton(
              value: value,
              onChanged: onChanged,
              width: 60,
              height: 30,
              activeColor: colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}