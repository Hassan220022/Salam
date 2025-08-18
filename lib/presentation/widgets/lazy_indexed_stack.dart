import 'package:flutter/material.dart';

/// A lazy-loading IndexedStack that only builds children when they're first displayed
class LazyIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration animationDuration;
  final Curve animationCurve;

  const LazyIndexedStack({
    Key? key,
    required this.index,
    required this.children,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
  }) : super(key: key);

  @override
  State<LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<LazyIndexedStack>
    with TickerProviderStateMixin {
  final Map<int, bool> _loadedChildren = {};
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int? _previousIndex;

  @override
  void initState() {
    super.initState();
    _loadedChildren[widget.index] = true;
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: widget.animationCurve,
    ));
    _animationController.forward();
  }

  @override
  void didUpdateWidget(LazyIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _loadedChildren[widget.index] = true;
      _previousIndex = oldWidget.index;
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return IndexedStack(
          index: widget.index,
          children: List.generate(widget.children.length, (i) {
            if (!_loadedChildren.containsKey(i)) {
              return const SizedBox.shrink();
            }
            
            final isCurrentIndex = i == widget.index;
            final opacity = isCurrentIndex ? _fadeAnimation.value : 1.0;
            
            return Opacity(
              opacity: opacity,
              child: TickerMode(
                enabled: isCurrentIndex,
                child: widget.children[i],
              ),
            );
          }),
        );
      },
    );
  }
}

/// A widget that builds its child only when it becomes visible
class LazyLoadWidget extends StatefulWidget {
  final Widget Function(BuildContext context) builder;
  final Widget placeholder;
  final bool isVisible;

  const LazyLoadWidget({
    Key? key,
    required this.builder,
    required this.isVisible,
    this.placeholder = const SizedBox.shrink(),
  }) : super(key: key);

  @override
  State<LazyLoadWidget> createState() => _LazyLoadWidgetState();
}

class _LazyLoadWidgetState extends State<LazyLoadWidget> {
  bool _hasBeenVisible = false;
  Widget? _child;

  @override
  void didUpdateWidget(LazyLoadWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !_hasBeenVisible) {
      setState(() {
        _hasBeenVisible = true;
        _child = widget.builder(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasBeenVisible && widget.isVisible) {
      _hasBeenVisible = true;
      _child = widget.builder(context);
    }

    return _hasBeenVisible ? _child! : widget.placeholder;
  }
}

/// A visibility detector that notifies when a widget becomes visible
class VisibilityDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback? onVisible;
  final VoidCallback? onInvisible;
  final double visibilityThreshold;

  const VisibilityDetector({
    Key? key,
    required this.child,
    this.onVisible,
    this.onInvisible,
    this.visibilityThreshold = 0.1,
  }) : super(key: key);

  @override
  State<VisibilityDetector> createState() => _VisibilityDetectorState();
}

class _VisibilityDetectorState extends State<VisibilityDetector> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          
          final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox == null || !renderBox.hasSize) return;

          final position = renderBox.localToGlobal(Offset.zero);
          final size = renderBox.size;
          final screenHeight = MediaQuery.of(context).size.height;

          final visibleHeight = (position.dy + size.height).clamp(0.0, screenHeight) -
              position.dy.clamp(0.0, screenHeight);
          final visibilityFraction = visibleHeight / size.height;

          final isNowVisible = visibilityFraction >= widget.visibilityThreshold;

          if (isNowVisible != _isVisible) {
            setState(() {
              _isVisible = isNowVisible;
            });

            if (isNowVisible) {
              widget.onVisible?.call();
            } else {
              widget.onInvisible?.call();
            }
          }
        });
        return false;
      },
      child: widget.child,
    );
  }
}