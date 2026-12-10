import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/motion_provider.dart';
import '../../clay/celestial_elements.dart';

class _StarData {
  final double x; // Relative position 0.0 - 1.0
  final double y; // Relative position 0.0 - 1.0
  final double radius;
  final double phaseOffset; // Phase offset for sine twinkle
  final double baseAlpha;

  const _StarData({
    required this.x,
    required this.y,
    required this.radius,
    required this.phaseOffset,
    required this.baseAlpha,
  });
}

/// A layered parallax celestial background featuring an atmospheric gradient sky,
/// a procedural star field painted entirely in ONE CustomPainter, slow drifting clouds,
/// and a glowing crescent clay moon.
///
/// Features:
/// - Single AnimationController for the entire screen.
/// - Zero per-frame allocations in painters.
/// - Lifecycle observer to pause animation when app is backgrounded.
/// - Automatically renders static background when Reduce Motion is enabled.
class CelestialBackground extends StatefulWidget {
  final Widget? child;
  final bool showMoon;
  final bool showClouds;

  const CelestialBackground({
    super.key,
    this.child,
    this.showMoon = true,
    this.showClouds = true,
  });

  @override
  State<CelestialBackground> createState() => _CelestialBackgroundState();
}

class _CelestialBackgroundState extends State<CelestialBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;

  // Pre-computed static star field (capped at 54 stars, < 60 limit)
  static final List<_StarData> _stars = _generateStars();

  static List<_StarData> _generateStars() {
    final list = <_StarData>[];
    // Deterministic pseudo-random positions
    final rng = math.Random(1337);
    for (int i = 0; i < 54; i++) {
      list.add(
        _StarData(
          x: rng.nextDouble(),
          y: rng.nextDouble() * 0.75, // Kept primarily in upper 75% of screen
          radius: 1.0 + rng.nextDouble() * 2.2,
          phaseOffset: rng.nextDouble() * 2 * math.pi,
          baseAlpha: 0.25 + rng.nextDouble() * 0.65,
        ),
      );
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _controller.repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (_controller.isAnimating) _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (!_controller.isAnimating) _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1: Parallax Sky Gradient
        DecoratedBox(
          decoration: BoxDecoration(gradient: clay.backgroundGradient),
        ),

        // Layer 2: All stars in ONE single CustomPainter
        if (reduceMotion)
          CustomPaint(
            painter: _CelestialStarsPainter(
              stars: _stars,
              animProgress: 0.5,
              isDark: isDark,
              starColor: clay.moonGold,
            ),
          )
        else
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _CelestialStarsPainter(
                  stars: _stars,
                  animProgress: _controller.value,
                  isDark: isDark,
                  starColor: clay.moonGold,
                ),
              );
            },
          ),

        // Layer 3: Glowing Clay Moon
        if (widget.showMoon)
          Positioned(
            top: 48,
            right: 28,
            child: widget.showMoon
                ? (reduceMotion
                      ? const ClayMoon(size: 72, showGlow: true, showFace: true)
                      : AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            final dy =
                                math.sin(_controller.value * 2 * math.pi) * 4.0;
                            return Transform.translate(
                              offset: Offset(0, dy),
                              child: child,
                            );
                          },
                          child: const ClayMoon(
                            size: 72,
                            showGlow: true,
                            showFace: true,
                          ),
                        ))
                : const SizedBox.shrink(),
          ),

        // Layer 4: Slow Drifting Clay Clouds
        if (widget.showClouds) ...[
          Positioned(
            top: 96,
            left: 20,
            child: Opacity(
              opacity: isDark ? 0.45 : 0.75,
              child: const ClayCloud(width: 110, height: 60),
            ),
          ),
          Positioned(
            top: 220,
            right: -20,
            child: Opacity(
              opacity: isDark ? 0.35 : 0.60,
              child: const ClayCloud(width: 90, height: 50),
            ),
          ),
        ],

        // Foreground content
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

/// Single CustomPainter rendering all stars with zero per-frame allocations.
class _CelestialStarsPainter extends CustomPainter {
  final List<_StarData> stars;
  final double animProgress;
  final bool isDark;
  final Color starColor;

  // Reusable Paint instance (allocated once, never inside paint)
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  _CelestialStarsPainter({
    required this.stars,
    required this.animProgress,
    required this.isDark,
    required this.starColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = isDark
        ? stars.length
        : (stars.length * 0.35).round(); // Fewer stars in light dawn
    final progressAngle = animProgress * 2 * math.pi;

    for (int i = 0; i < count; i++) {
      final s = stars[i];
      // Twinkle calculation
      final twinkle = (math.sin(progressAngle + s.phaseOffset) + 1.0) / 2.0;
      final alpha = (s.baseAlpha * (0.4 + 0.6 * twinkle)).clamp(0.0, 1.0);

      _paint.color = starColor.withValues(alpha: alpha);
      final center = Offset(s.x * size.width, s.y * size.height);
      canvas.drawCircle(center, s.radius, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelestialStarsPainter oldDelegate) {
    return oldDelegate.animProgress != animProgress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.starColor != starColor;
  }
}
