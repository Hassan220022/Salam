import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class NeumorphicButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final double borderRadius;
  final double depth;
  final bool enableHaptics;
  final Duration animationDuration;

  const NeumorphicButton({
    Key? key,
    required this.child,
    this.onPressed,
    this.width,
    this.height,
    this.padding,
    this.color,
    this.borderRadius = 16.0,
    this.depth = 4.0,
    this.enableHaptics = true,
    this.animationDuration = const Duration(milliseconds: 150),
  }) : super(key: key);

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    
    setState(() => _isPressed = true);
    _controller.forward();
    
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed == null) return;
    
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    if (widget.onPressed == null) return;
    
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = widget.color ?? theme.colorScheme.surface;
    
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final depth = widget.depth * (1 - _animation.value);
          
          return Container(
            width: widget.width,
            height: widget.height,
            padding: widget.padding ?? const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: [
                // Light shadow
                BoxShadow(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.7),
                  offset: Offset(-depth, -depth),
                  blurRadius: depth * 2,
                ),
                // Dark shadow
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.4)
                      : Colors.black.withOpacity(0.15),
                  offset: Offset(depth, depth),
                  blurRadius: depth * 2,
                ),
              ],
            ),
            child: Transform.scale(
              scale: 1 - (_animation.value * 0.02),
              child: widget.child,
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 300.ms).scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: 300.ms,
          curve: Curves.easeOutBack,
        );
  }
}

// Neumorphic Icon Button
class NeumorphicIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final double depth;

  const NeumorphicIconButton({
    Key? key,
    required this.icon,
    this.onPressed,
    this.size = 48.0,
    this.iconColor,
    this.backgroundColor,
    this.depth = 4.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return NeumorphicButton(
      onPressed: onPressed,
      width: size,
      height: size,
      padding: EdgeInsets.zero,
      borderRadius: size / 2,
      depth: depth,
      color: backgroundColor,
      child: Icon(
        icon,
        color: iconColor ?? theme.colorScheme.primary,
        size: size * 0.5,
      ),
    );
  }
}

// Neumorphic Toggle Button
class NeumorphicToggleButton extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? activeChild;
  final Widget? inactiveChild;
  final Color? activeColor;
  final Color? inactiveColor;
  final double width;
  final double height;

  const NeumorphicToggleButton({
    Key? key,
    required this.value,
    this.onChanged,
    this.activeChild,
    this.inactiveChild,
    this.activeColor,
    this.inactiveColor,
    this.width = 100,
    this.height = 50,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: value
              ? (activeColor ?? theme.colorScheme.primary)
              : (inactiveColor ?? theme.colorScheme.surface),
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.4)
                  : Colors.black.withOpacity(0.15),
              offset: const Offset(2, 2),
              blurRadius: 4,
            ),
            BoxShadow(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.white.withOpacity(0.7),
              offset: const Offset(-2, -2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: value
                ? (activeChild ?? Icon(
                    Icons.check,
                    color: theme.colorScheme.onPrimary,
                    key: const ValueKey('active'),
                  ))
                : (inactiveChild ?? Icon(
                    Icons.close,
                    color: theme.colorScheme.onSurface,
                    key: const ValueKey('inactive'),
                  )),
          ),
        ),
      ),
    );
  }
}