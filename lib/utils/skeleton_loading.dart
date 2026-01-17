import 'package:flutter/material.dart';

/// Shimmer effect widget for skeleton loading animations
class ShimmerEffect extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const ShimmerEffect({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: [
                0.0,
                0.5 + _animation.value * 0.25,
                1.0,
              ],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: widget.child,
        );
      },
      child: widget.child,
    );
  }
}

/// Skeleton box for placeholder content
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton circle for avatar placeholders
class SkeletonCircle extends StatelessWidget {
  final double size;
  final EdgeInsetsGeometry? margin;

  const SkeletonCircle({
    super.key,
    this.size = 48,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      margin: margin,
      decoration: const BoxDecoration(
        color: Color(0xFFE0E0E0),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Skeleton text line for text placeholders
class SkeletonLine extends StatelessWidget {
  final double? width;
  final double height;
  final EdgeInsetsGeometry? margin;

  const SkeletonLine({
    super.key,
    this.width,
    this.height = 16,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

/// Pre-built skeleton for card layouts
class SkeletonCard extends StatelessWidget {
  final double? width;
  final double height;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const SkeletonCard({
    super.key,
    this.width,
    this.height = 120,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLine(width: 100, height: 12),
          const SizedBox(height: 8),
          const SkeletonLine(height: 14),
          const SizedBox(height: 4),
          SkeletonLine(width: MediaQuery.of(context).size.width * 0.6, height: 14),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonBox(width: 60, height: 24, borderRadius: 12),
              const SkeletonCircle(size: 24),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pre-built skeleton for list items
class SkeletonListItem extends StatelessWidget {
  final bool hasLeading;
  final bool hasTrailing;
  final EdgeInsetsGeometry? margin;

  const SkeletonListItem({
    super.key,
    this.hasLeading = true,
    this.hasTrailing = false,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (hasLeading) ...[
            const SkeletonCircle(size: 48),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLine(height: 16),
                const SizedBox(height: 8),
                SkeletonLine(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 12,
                ),
              ],
            ),
          ),
          if (hasTrailing) ...[
            const SizedBox(width: 16),
            const SkeletonBox(width: 40, height: 40, borderRadius: 8),
          ],
        ],
      ),
    );
  }
}

/// Pre-built skeleton for grid items
class SkeletonGridItem extends StatelessWidget {
  final double? aspectRatio;

  const SkeletonGridItem({
    super.key,
    this.aspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFE0E0E0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SkeletonLine(height: 12),
                  const SizedBox(height: 4),
                  SkeletonLine(width: 60, height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pre-built skeleton for carousel items
class SkeletonCarouselItem extends StatelessWidget {
  final double width;
  final double height;

  const SkeletonCarouselItem({
    super.key,
    this.width = 280,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

/// Pre-built skeleton for the homepage welcome section
class SkeletonWelcomeSection extends StatelessWidget {
  const SkeletonWelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const SkeletonCircle(size: 60),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonLine(width: 120, height: 20),
                  const SizedBox(height: 8),
                  SkeletonLine(width: 180, height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pre-built skeleton for reminder grid
class SkeletonReminderGrid extends StatelessWidget {
  const SkeletonReminderGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 100, borderRadius: 12)),
                const SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 100, borderRadius: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 100, borderRadius: 12)),
                const SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 100, borderRadius: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pre-built skeleton for BSE history list
class SkeletonHistoryList extends StatelessWidget {
  final int itemCount;

  const SkeletonHistoryList({
    super.key,
    this.itemCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return const SkeletonListItem(
            hasLeading: true,
            hasTrailing: true,
          );
        },
      ),
    );
  }
}

/// Pre-built skeleton for carousel section
class SkeletonCarouselSection extends StatelessWidget {
  final String? title;
  final int itemCount;

  const SkeletonCarouselSection({
    super.key,
    this.title,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SkeletonLine(width: 150, height: 20),
            ),
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                return const SkeletonCarouselItem();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Pre-built skeleton for memory game grid
class SkeletonGameGrid extends StatelessWidget {
  final int columns;
  final int rows;

  const SkeletonGameGrid({
    super.key,
    this.columns = 4,
    this.rows = 3,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: columns * rows,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(8),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Pre-built skeleton for profile section
class SkeletonProfileSection extends StatelessWidget {
  const SkeletonProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Column(
        children: [
          const SkeletonCircle(size: 100),
          const SizedBox(height: 16),
          const SkeletonLine(width: 150, height: 24),
          const SizedBox(height: 8),
          SkeletonLine(width: 200, height: 14),
        ],
      ),
    );
  }
}

/// Lazy loading image widget with placeholder
class LazyLoadImage extends StatefulWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const LazyLoadImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<LazyLoadImage> createState() => _LazyLoadImageState();
}

class _LazyLoadImageState extends State<LazyLoadImage> {
  bool _isLoaded = false;
  ImageProvider? _imageProvider;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    _imageProvider = AssetImage(widget.assetPath);
    if (mounted) {
      await precacheImage(_imageProvider!, context).then((_) {
        if (mounted) {
          setState(() {
            _isLoaded = true;
          });
        }
      }).catchError((error) {
        if (mounted) {
          setState(() {
            _isLoaded = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (!_isLoaded) {
      imageWidget = widget.placeholder ??
          Container(
            width: widget.width,
            height: widget.height,
            color: const Color(0xFFE0E0E0),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD04868)),
              ),
            ),
          );
    } else {
      imageWidget = Image.asset(
        widget.assetPath,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (context, error, stackTrace) {
          return widget.errorWidget ??
              Container(
                width: widget.width,
                height: widget.height,
                color: const Color(0xFFE0E0E0),
                child: const Icon(Icons.broken_image, color: Colors.grey),
              );
        },
      );
    }

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}

/// Image precaching utility
class ImagePrecacher {
  static final Set<String> _cachedImages = {};

  /// Precache a single image
  static Future<void> precache(BuildContext context, String assetPath) async {
    if (_cachedImages.contains(assetPath)) return;

    try {
      await precacheImage(AssetImage(assetPath), context);
      _cachedImages.add(assetPath);
    } catch (e) {
      // Image failed to precache, ignore
    }
  }

  /// Precache multiple images
  static Future<void> precacheMultiple(
    BuildContext context,
    List<String> assetPaths,
  ) async {
    await Future.wait(
      assetPaths.map((path) => precache(context, path)),
    );
  }

  /// Precache images for a PageView (current, previous, next)
  static Future<void> precacheForPageView(
    BuildContext context,
    List<String> allImages,
    int currentIndex,
  ) async {
    final imagesToCache = <String>[];

    // Current page
    if (currentIndex >= 0 && currentIndex < allImages.length) {
      imagesToCache.add(allImages[currentIndex]);
    }

    // Previous page
    if (currentIndex > 0) {
      imagesToCache.add(allImages[currentIndex - 1]);
    }

    // Next page
    if (currentIndex < allImages.length - 1) {
      imagesToCache.add(allImages[currentIndex + 1]);
    }

    await precacheMultiple(context, imagesToCache);
  }

  /// Clear cache (useful for memory management)
  static void clearCache() {
    _cachedImages.clear();
  }

  /// Check if image is cached
  static bool isCached(String assetPath) {
    return _cachedImages.contains(assetPath);
  }
}
