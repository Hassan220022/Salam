import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_container.dart';
import 'neumorphic_button.dart';
import '../../domain/entities/surah_entity.dart';

class ModernVerseCard extends StatefulWidget {
  final Verse verse;
  final String? translation;
  final VoidCallback? onPlay;
  final VoidCallback? onBookmark;
  final VoidCallback? onShare;
  final bool isPlaying;
  final bool isBookmarked;
  final int index;
  final bool enableGlassmorphism;

  const ModernVerseCard({
    Key? key,
    required this.verse,
    this.translation,
    this.onPlay,
    this.onBookmark,
    this.onShare,
    this.isPlaying = false,
    this.isBookmarked = false,
    this.index = 0,
    this.enableGlassmorphism = true,
  }) : super(key: key);

  @override
  State<ModernVerseCard> createState() => _ModernVerseCardState();
}

class _ModernVerseCardState extends State<ModernVerseCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleActions() {
    setState(() {
      _showActions = !_showActions;
      if (_showActions) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    Widget cardContent = Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        children: [
          // Main Card Content
          InkWell(
            onTap: _toggleActions,
            onLongPress: () {
              HapticFeedback.mediumImpact();
              widget.onBookmark?.call();
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Verse Number Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.primary,
                              colorScheme.primary.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'Verse ${widget.verse.numberInSurah}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (widget.isBookmarked)
                        Icon(
                          Icons.bookmark,
                          color: colorScheme.primary,
                          size: 20,
                        ).animate()
                            .scale(duration: 300.ms, curve: Curves.easeOutBack),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Arabic Text
                  Text(
                    widget.verse.arabicText,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 28,
                      height: 2.0,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),

                  // Translation
                  if (widget.translation != null) ...[
                    const SizedBox(height: 16),
                    Divider(
                      color: colorScheme.outline.withOpacity(0.2),
                      thickness: 1,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.translation!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Floating Action Buttons
          if (_showActions)
            Positioned(
              right: 16,
              bottom: 16,
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.onPlay != null)
                          _buildActionButton(
                            icon: widget.isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            onPressed: widget.onPlay!,
                            color: colorScheme.primary,
                            delay: 0.ms,
                          ),
                        if (widget.onBookmark != null)
                          _buildActionButton(
                            icon: widget.isBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_outline,
                            onPressed: widget.onBookmark!,
                            color: Colors.orange,
                            delay: 50.ms,
                          ),
                        if (widget.onShare != null)
                          _buildActionButton(
                            icon: Icons.share_outlined,
                            onPressed: widget.onShare!,
                            color: Colors.blue,
                            delay: 100.ms,
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),

          // Playing Indicator
          if (widget.isPlaying)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(),
              ).shimmer(
                duration: 2.seconds,
                color: colorScheme.primary.withOpacity(0.3),
              ),
            ),
        ],
      ),
    );

    if (widget.enableGlassmorphism) {
      cardContent = GlassmorphicContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        borderRadius: 20,
        child: cardContent,
      );
    } else {
      cardContent = Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: cardContent,
      );
    }

    return cardContent
        .animate()
        .fadeIn(
          duration: 600.ms,
          delay: (50 * widget.index).ms,
        )
        .slideY(
          begin: 0.1,
          end: 0,
          duration: 600.ms,
          delay: (50 * widget.index).ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    required Duration delay,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: NeumorphicIconButton(
        icon: icon,
        onPressed: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        size: 48,
        iconColor: color,
        backgroundColor: color.withOpacity(0.1),
      ),
    ).animate()
        .scale(
          delay: delay,
          duration: 300.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(delay: delay);
  }
}

// Compact Verse Widget for continuous reading
class CompactVerseWidget extends StatelessWidget {
  final Verse verse;
  final String? translation;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const CompactVerseWidget({
    Key? key,
    required this.verse,
    this.translation,
    this.isHighlighted = false,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isHighlighted
              ? colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          border: isHighlighted
              ? Border(
                  left: BorderSide(
                    color: colorScheme.primary,
                    width: 3,
                  ),
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${verse.numberInSurah}',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (isHighlighted)
                  Icon(
                    Icons.volume_up,
                    color: colorScheme.primary,
                    size: 16,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              verse.arabicText,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                height: 1.8,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
            if (translation != null) ...[
              const SizedBox(height: 8),
              Text(
                translation!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}