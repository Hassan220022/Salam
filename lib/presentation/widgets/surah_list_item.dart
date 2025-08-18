import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_container.dart';
import 'neumorphic_button.dart';
import '../../domain/entities/surah_entity.dart';

class ModernSurahListItem extends StatefulWidget {
  final Surah surah;
  final VoidCallback onTap;
  final VoidCallback? onBookmark;
  final VoidCallback? onDownload;
  final bool isDownloaded;
  final int index;

  const ModernSurahListItem({
    Key? key,
    required this.surah,
    required this.onTap,
    this.onBookmark,
    this.onDownload,
    this.isDownloaded = false,
    this.index = 0,
  }) : super(key: key);

  @override
  State<ModernSurahListItem> createState() => _ModernSurahListItemState();
}

class _ModernSurahListItemState extends State<ModernSurahListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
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

  Widget _buildRevelationIcon() {
    String assetPath = '';
    if (widget.surah.revelationType.toLowerCase() == 'meccan') {
      assetPath = 'assets/icon/kaaba.png';
    } else if (widget.surah.revelationType.toLowerCase() == 'medinan') {
      assetPath = 'assets/icon/dome.png';
    }
    
    return Image.asset(
      assetPath,
      width: 24,
      height: 24,
      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: GlassmorphicContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 20,
                blur: _isPressed ? 15 : 10,
                opacity: _isPressed ? 0.15 : 0.1,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withOpacity(0.05),
                    colorScheme.secondary.withOpacity(0.05),
                  ],
                ),
                child: Row(
                  children: [
                    // Surah Number Container
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          widget.surah.number.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ).animate()
                        .scale(
                          delay: (50 * widget.index).ms,
                          duration: 400.ms,
                          curve: Curves.easeOutBack,
                        ),

                    const SizedBox(width: 16),

                    // Surah Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.surah.englishName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                widget.surah.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFamily: 'Amiri',
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildRevelationIcon(),
                              const SizedBox(width: 8),
                              Text(
                                widget.surah.revelationType,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.format_list_numbered,
                                size: 16,
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.surah.numberOfAyahs} verses',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.surah.englishNameTranslation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.onBookmark != null)
                          NeumorphicIconButton(
                            icon: Icons.bookmark_outline,
                            onPressed: widget.onBookmark,
                            size: 36,
                            depth: 2,
                          ),
                        const SizedBox(height: 8),
                        if (widget.onDownload != null)
                          NeumorphicIconButton(
                            icon: widget.isDownloaded
                                ? Icons.download_done
                                : Icons.download_outlined,
                            onPressed: widget.onDownload,
                            size: 36,
                            depth: 2,
                            iconColor: widget.isDownloaded
                                ? Colors.green
                                : colorScheme.primary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate()
                .fadeIn(
                  delay: (50 * widget.index).ms,
                  duration: 600.ms,
                )
                .slideX(
                  begin: 0.2,
                  end: 0,
                  delay: (50 * widget.index).ms,
                  duration: 600.ms,
                  curve: Curves.easeOutCubic,
                ),
          );
        },
      ),
    );
  }
}

// Compact Surah Card for Grid View
class CompactSurahCard extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;
  final int index;

  const CompactSurahCard({
    Key? key,
    required this.surah,
    required this.onTap,
    this.index = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.7),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                surah.number.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            surah.englishName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            surah.name,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'Amiri',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            '${surah.numberOfAyahs} verses',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
              fontSize: 11,
            ),
          ),
        ],
      ),
    ).animate()
        .scale(
          delay: (30 * index).ms,
          duration: 400.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(
          delay: (30 * index).ms,
          duration: 400.ms,
        );
  }
}