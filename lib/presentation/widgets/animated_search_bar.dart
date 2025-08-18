import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_container.dart';

class AnimatedSearchBar extends StatefulWidget {
  final ValueChanged<String>? onChanged;
  final VoidCallback? onVoiceSearch;
  final String? hintText;
  final TextEditingController? controller;
  final bool enableVoiceSearch;

  const AnimatedSearchBar({
    Key? key,
    this.onChanged,
    this.onVoiceSearch,
    this.hintText,
    this.controller,
    this.enableVoiceSearch = true,
  }) : super(key: key);

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  late TextEditingController _textController;
  bool _isExpanded = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _textController = widget.controller ?? TextEditingController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _focusNode.addListener(() {
      if (_focusNode.hasFocus && !_isExpanded) {
        _expand();
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _textController.dispose();
    }
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _expand() {
    setState(() => _isExpanded = true);
    _animationController.forward();
  }

  void _collapse() {
    if (_textController.text.isEmpty) {
      setState(() => _isExpanded = false);
      _animationController.reverse();
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (context, child) {
        return GlassmorphicContainer(
          width: _isExpanded
              ? MediaQuery.of(context).size.width - 32
              : 56,
          height: 56,
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              // Search Icon Button
              IconButton(
                icon: Icon(
                  _isExpanded ? Icons.arrow_back : Icons.search,
                  color: colorScheme.onSurface,
                ),
                onPressed: () {
                  if (_isExpanded) {
                    _collapse();
                  } else {
                    _expand();
                  }
                },
              ).animate(target: _isExpanded ? 1 : 0)
                .rotate(begin: 0, end: 0.5, duration: 300.ms),

              // Expanded Search Field
              if (_isExpanded) ...[
                Expanded(
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    onChanged: widget.onChanged,
                    style: TextStyle(color: colorScheme.onSurface),
                    decoration: InputDecoration(
                      hintText: widget.hintText ?? 'Search Quran...',
                      hintStyle: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 100.ms)
                      .slideX(begin: -0.2, end: 0, duration: 300.ms),
                ),

                // Clear Button
                if (_textController.text.isNotEmpty)
                  IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                    onPressed: () {
                      _textController.clear();
                      widget.onChanged?.call('');
                    },
                  ).animate()
                      .scale(begin: const Offset(0, 0), end: const Offset(1, 1))
                      .fadeIn(),

                // Voice Search Button
                if (widget.enableVoiceSearch)
                  IconButton(
                    icon: Icon(
                      Icons.mic,
                      color: colorScheme.primary,
                    ),
                    onPressed: widget.onVoiceSearch,
                  ).animate()
                      .scale(begin: const Offset(0, 0), end: const Offset(1, 1))
                      .fadeIn(delay: 200.ms),
              ],
            ],
          ),
        );
      },
    );
  }
}

// Animated Search Suggestions
class AnimatedSearchSuggestions extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String>? onSuggestionTap;
  final bool isVisible;

  const AnimatedSearchSuggestions({
    Key? key,
    required this.suggestions,
    this.onSuggestionTap,
    this.isVisible = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isVisible || suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return GlassmorphicContainer(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: suggestions
            .take(5)
            .map((suggestion) => _buildSuggestionItem(context, suggestion))
            .toList(),
      ),
    ).animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: -0.1, end: 0, duration: 300.ms);
  }

  Widget _buildSuggestionItem(BuildContext context, String suggestion) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: () => onSuggestionTap?.call(suggestion),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.history,
              size: 20,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                suggestion,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16,
                ),
              ),
            ),
            Icon(
              Icons.north_west,
              size: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}