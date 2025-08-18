import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// A widget wrapper that enhances accessibility
class AccessibleWidget extends StatelessWidget {
  final Widget child;
  final String? label;
  final String? hint;
  final String? value;
  final bool? isButton;
  final bool? isHeader;
  final bool? isLiveRegion;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AccessibleWidget({
    Key? key,
    required this.child,
    this.label,
    this.hint,
    this.value,
    this.isButton,
    this.isHeader,
    this.isLiveRegion,
    this.onTap,
    this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: hint,
      value: value,
      button: isButton ?? false,
      header: isHeader ?? false,
      liveRegion: isLiveRegion ?? false,
      onTap: onTap,
      onLongPress: onLongPress,
      child: child,
    );
  }
}

/// Screen reader announcement service
class ScreenReaderService {
  static final ScreenReaderService _instance = ScreenReaderService._internal();
  factory ScreenReaderService() => _instance;
  ScreenReaderService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    
    _isInitialized = true;
  }

  Future<void> announce(String message, {bool interrupt = false}) async {
    if (!_isInitialized) await initialize();
    
    if (interrupt) {
      await _tts.stop();
    }
    
    await _tts.speak(message);
  }

  Future<void> announceArabic(String message, {bool interrupt = false}) async {
    if (!_isInitialized) await initialize();
    
    await _tts.setLanguage('ar');
    
    if (interrupt) {
      await _tts.stop();
    }
    
    await _tts.speak(message);
    
    // Reset to English
    await _tts.setLanguage('en-US');
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  void dispose() {
    _tts.stop();
  }
}

/// High contrast theme wrapper
class HighContrastWrapper extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const HighContrastWrapper({
    Key? key,
    required this.child,
    required this.enabled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Theme(
      data: _buildHighContrastTheme(context),
      child: child,
    );
  }

  ThemeData _buildHighContrastTheme(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (isDark) {
      return ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.white,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          onPrimary: Colors.black,
          secondary: Colors.white,
          onSecondary: Colors.black,
          surface: Color(0xFF121212),
          onSurface: Colors.white,
          error: Colors.red,
          onError: Colors.black,
        ),
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      );
    } else {
      return ThemeData(
        brightness: Brightness.light,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
          secondary: Colors.black,
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
          error: Colors.red,
          onError: Colors.white,
        ),
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
        ),
      );
    }
  }
}

/// Large touch target wrapper
class LargeTouchTarget extends StatelessWidget {
  final Widget child;
  final double minSize;
  final VoidCallback? onTap;

  const LargeTouchTarget({
    Key? key,
    required this.child,
    this.minSize = 48.0,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minSize,
          minHeight: minSize,
        ),
        child: Center(child: child),
      ),
    );
  }
}

/// Focus indicator for keyboard navigation
class FocusIndicator extends StatefulWidget {
  final Widget child;
  final Color? focusColor;
  final double borderWidth;
  final BorderRadius? borderRadius;

  const FocusIndicator({
    Key? key,
    required this.child,
    this.focusColor,
    this.borderWidth = 3.0,
    this.borderRadius,
  }) : super(key: key);

  @override
  State<FocusIndicator> createState() => _FocusIndicatorState();
}

class _FocusIndicatorState extends State<FocusIndicator> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final focusColor = widget.focusColor ?? Theme.of(context).colorScheme.primary;

    return Focus(
      focusNode: _focusNode,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          border: _isFocused
              ? Border.all(
                  color: focusColor,
                  width: widget.borderWidth,
                )
              : null,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Accessible color contrast checker
class ColorContrastChecker {
  static double calculateContrast(Color foreground, Color background) {
    final l1 = _relativeLuminance(foreground);
    final l2 = _relativeLuminance(background);
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color color) {
    final r = _linearize(color.red / 255.0);
    final g = _linearize(color.green / 255.0);
    final b = _linearize(color.blue / 255.0);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  static double _linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : ((channel + 0.055) / 1.055) * ((channel + 0.055) / 1.055);
  }

  static bool meetsWCAGAA(Color foreground, Color background) {
    return calculateContrast(foreground, background) >= 4.5;
  }

  static bool meetsWCAGAAA(Color foreground, Color background) {
    return calculateContrast(foreground, background) >= 7.0;
  }
}

/// Voice command widget
class VoiceCommandWidget extends StatefulWidget {
  final Widget child;
  final Map<String, VoidCallback> commands;
  final bool enabled;

  const VoiceCommandWidget({
    Key? key,
    required this.child,
    required this.commands,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<VoiceCommandWidget> createState() => _VoiceCommandWidgetState();
}

class _VoiceCommandWidgetState extends State<VoiceCommandWidget> {
  // Voice command implementation would go here
  
  @override
  Widget build(BuildContext context) {
    // For now, just return the child
    // In a real implementation, this would listen for voice commands
    return widget.child;
  }
}