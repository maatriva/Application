import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/clay_theme.dart';

/// A plump, luminous clay moon sculpted with gentle contours and a soft celestial glow.
class ClayMoon extends StatelessWidget {
  final double size;
  final bool showGlow;
  final bool showFace;

  const ClayMoon({
    super.key,
    this.size = 80,
    this.showGlow = true,
    this.showFace = true,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showGlow ? clay.celestialGlow : null,
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _ClayMoonPainter(
          gradient: clay.moonGlowGradient,
          showFace: showFace,
          isDark: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
    );
  }
}

class _ClayMoonPainter extends CustomPainter {
  final LinearGradient gradient;
  final bool showFace;
  final bool isDark;

  _ClayMoonPainter({
    required this.gradient,
    required this.showFace,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Base Moon Body
    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);

    // Inner Soft Shadow / Bevel (tactile clay depth)
    final shadowPaint = Paint()
      ..color = const Color(0xFFD49C30).withValues(alpha: isDark ? 0.35 : 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.12
      ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 3);

    canvas.drawCircle(center, radius * 0.94, shadowPaint);

    // Top Gloss Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.08
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final highlightArc = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: radius * 0.88),
        -math.pi * 0.8,
        math.pi * 0.6,
      );
    canvas.drawPath(highlightArc, highlightPaint);

    // Sleeping / Peaceful Eyes & Smile
    if (showFace && size.width >= 40) {
      final faceColor = isDark
          ? const Color(0xFF5D4037).withValues(alpha: 0.85)
          : const Color(0xFF6B4E26).withValues(alpha: 0.8);

      final eyePaint = Paint()
        ..color = faceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, size.width * 0.035)
        ..strokeCap = StrokeCap.round;

      // Left eye (gentle smiling curve)
      final leftEyePath = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(
              center.dx - radius * 0.32,
              center.dy - radius * 0.05,
            ),
            width: radius * 0.28,
            height: radius * 0.18,
          ),
          0,
          math.pi,
        );
      canvas.drawPath(leftEyePath, eyePaint);

      // Right eye (gentle smiling curve)
      final rightEyePath = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(
              center.dx + radius * 0.32,
              center.dy - radius * 0.05,
            ),
            width: radius * 0.28,
            height: radius * 0.18,
          ),
          0,
          math.pi,
        );
      canvas.drawPath(rightEyePath, eyePaint);

      // Sweet Rosy Cheeks
      final cheekPaint = Paint()
        ..color = const Color(0xFFFF8DA1).withValues(alpha: 0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx - radius * 0.45, center.dy + radius * 0.2),
        radius * 0.14,
        cheekPaint,
      );
      canvas.drawCircle(
        Offset(center.dx + radius * 0.45, center.dy + radius * 0.2),
        radius * 0.14,
        cheekPaint,
      );

      // Sweet smiling mouth
      final mouthPath = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + radius * 0.22),
            width: radius * 0.22,
            height: radius * 0.16,
          ),
          0.1,
          math.pi - 0.2,
        );
      canvas.drawPath(mouthPath, eyePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ClayMoonPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.showFace != showFace ||
        oldDelegate.isDark != isDark;
  }
}

/// A soft, pillowy sculpted clay cloud.
class ClayCloud extends StatelessWidget {
  final double width;
  final double height;
  final Color? color;

  const ClayCloud({super.key, this.width = 120, this.height = 70, this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor =
        color ?? (isDark ? const Color(0xFF3B3375) : const Color(0xFFFFF8F2));

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        size: Size(width, height),
        painter: _ClayCloudPainter(
          color: baseColor,
          shadowColor: isDark
              ? const Color(0xFF1E1742).withValues(alpha: 0.6)
              : const Color(0xFFE2C9B5).withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _ClayCloudPainter extends CustomPainter {
  final Color color;
  final Color shadowColor;

  _ClayCloudPainter({required this.color, required this.shadowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    // Multi-lobed pillowy cloud
    path.moveTo(w * 0.2, h * 0.75);
    path.lineTo(w * 0.8, h * 0.75);
    // Right bottom puff
    path.arcToPoint(
      Offset(w * 0.92, h * 0.55),
      radius: Radius.circular(h * 0.25),
    );
    // Right top puff
    path.arcToPoint(
      Offset(w * 0.75, h * 0.3),
      radius: Radius.circular(w * 0.2),
    );
    // Center big high puff
    path.arcToPoint(
      Offset(w * 0.42, h * 0.25),
      radius: Radius.circular(w * 0.24),
    );
    // Left top puff
    path.arcToPoint(
      Offset(w * 0.18, h * 0.45),
      radius: Radius.circular(w * 0.18),
    );
    // Left bottom curve
    path.arcToPoint(
      Offset(w * 0.2, h * 0.75),
      radius: Radius.circular(h * 0.25),
    );
    path.close();

    // Drop Shadow
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Cloud Fill
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Soft Gloss Top Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

    final highlightPath = Path()
      ..addArc(
        Rect.fromCenter(
          center: Offset(w * 0.58, h * 0.28),
          width: w * 0.32,
          height: h * 0.25,
        ),
        -math.pi * 0.9,
        math.pi * 0.7,
      );
    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _ClayCloudPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.shadowColor != shadowColor;
  }
}

/// A soft-cornered 4-pointed sculpted clay star.
class ClayStar extends StatelessWidget {
  final double size;
  final Color? color;
  final bool showGlow;

  const ClayStar({super.key, this.size = 28, this.color, this.showGlow = true});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final starColor = color ?? clay.moonGold;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: starColor.withValues(alpha: 0.4),
                  blurRadius: size * 0.45,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _ClayStarPainter(color: starColor),
      ),
    );
  }
}

class _ClayStarPainter extends CustomPainter {
  final Color color;

  _ClayStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final innerR = r * 0.32;

    final path = Path();
    for (int i = 0; i < 8; i++) {
      final radius = i.isEven ? r : innerR;
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final x = c.dx + radius * math.cos(angle);
      final y = c.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);

    // Center gloss dot
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c, innerR * 0.6, glossPaint);
  }

  @override
  bool shouldRepaint(covariant _ClayStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A tiny clay planet with an orbital ring.
class ClayPlanet extends StatelessWidget {
  final double size;
  final Color? planetColor;
  final Color? ringColor;

  const ClayPlanet({
    super.key,
    this.size = 44,
    this.planetColor,
    this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pColor = planetColor ?? (isDark ? clay.secondary : clay.primary);
    final rColor = ringColor ?? clay.moonGold;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _ClayPlanetPainter(planetColor: pColor, ringColor: rColor),
      ),
    );
  }
}

class _ClayPlanetPainter extends CustomPainter {
  final Color planetColor;
  final Color ringColor;

  _ClayPlanetPainter({required this.planetColor, required this.ringColor});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.32;

    // Back Half of the Ring
    final backRingPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, size.width * 0.06);

    final ringRect = Rect.fromCenter(
      center: c,
      width: size.width * 0.9,
      height: size.height * 0.32,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-math.pi / 7);
    canvas.translate(-c.dx, -c.dy);

    canvas.drawArc(ringRect, math.pi, math.pi, false, backRingPaint);

    // Planet Body
    final planetPaint = Paint()
      ..color = planetColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c, r, planetPaint);

    // Planet highlight
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(c.dx - r * 0.35, c.dy - r * 0.35),
      r * 0.35,
      glossPaint,
    );

    // Front Half of the Ring
    canvas.drawArc(ringRect, 0, math.pi, false, backRingPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClayPlanetPainter oldDelegate) {
    return oldDelegate.planetColor != planetColor ||
        oldDelegate.ringColor != ringColor;
  }
}
