import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'shimmer_loading.dart';

/// Optimized image widget with caching and lazy loading
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Duration fadeInDuration;
  final bool enableMemoryCache;

  const OptimizedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.enableMemoryCache = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // For local assets
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: width?.toInt(),
        cacheHeight: height?.toInt(),
      );
    }

    // For network images
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: fadeInDuration,
      memCacheWidth: enableMemoryCache ? width?.toInt() : null,
      memCacheHeight: enableMemoryCache ? height?.toInt() : null,
      placeholder: placeholder != null
          ? (context, url) => placeholder!
          : (context, url) => ShimmerContainer(
                width: width,
                height: height,
              ),
      errorWidget: errorWidget != null
          ? (context, url, error) => errorWidget!
          : (context, url, error) => Container(
                width: width,
                height: height,
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Icon(
                  Icons.broken_image_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
    );
  }
}

/// Optimized network image with blur hash placeholder
class BlurHashImage extends StatelessWidget {
  final String imageUrl;
  final String? blurHash;
  final double? width;
  final double? height;
  final BoxFit fit;

  const BlurHashImage({
    Key? key,
    required this.imageUrl,
    this.blurHash,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OptimizedImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: blurHash != null
          ? Container(
              width: width,
              height: height,
              color: Theme.of(context).colorScheme.surfaceVariant,
              // In a real implementation, you would decode the blur hash here
              // using a package like flutter_blurhash
            )
          : null,
    );
  }
}

/// Hero image with optimized loading
class OptimizedHeroImage extends StatelessWidget {
  final String tag;
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const OptimizedHeroImage({
    Key? key,
    required this.tag,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      child: OptimizedImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
      ),
    );
  }
}

/// Lazy loading image that loads when visible
class LazyImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double visibilityThreshold;

  const LazyImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.visibilityThreshold = 0.1,
  }) : super(key: key);

  @override
  State<LazyImage> createState() => _LazyImageState();
}

class _LazyImageState extends State<LazyImage> {
  bool _shouldLoad = false;

  @override
  Widget build(BuildContext context) {
    if (_shouldLoad) {
      return OptimizedImage(
        imageUrl: widget.imageUrl,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (!_shouldLoad) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            
            final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null || !renderBox.hasSize) return;

            final position = renderBox.localToGlobal(Offset.zero);
            final screenHeight = MediaQuery.of(context).size.height;
            
            if (position.dy < screenHeight * (1 + widget.visibilityThreshold)) {
              setState(() {
                _shouldLoad = true;
              });
            }
          });
        }
        return false;
      },
      child: Container(
        width: widget.width,
        height: widget.height,
        color: Theme.of(context).colorScheme.surfaceVariant,
      ),
    );
  }
}