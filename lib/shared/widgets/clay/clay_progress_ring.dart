import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';

/// A circular sculpted clay progress ring featuring an inner bevel,
/// soft rounded cap, and sweep gradient.
class ClayProgressRing extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double? progress;
  final double size;
  final double strokeWidth;
  final Widget? child;
  final Gradient? gradient;
  final Color? color;
  final Color? trackColor;

  const ClayProgressRing({
    super.key,
    this.value = 0.0,
    this.progress,
    this.size = 80.0,
    this.strokeWidth = 10.0,
    this.child,
    this.gradient,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final effProgress = (progress ?? value).clamp(0.0, 1.0);
    final ringGradient =
        gradient ??
        (color != null
            ? LinearGradient(colors: [color!, color!])
            : clay.primaryGradient);
    final track =
        trackColor ??
        (isDark ? const Color(0xFF241C48) : const Color(0xFFF4E5D8));

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ClayProgressRingPainter(
              progress: effProgress,
              strokeWidth: strokeWidth,
              trackColor: track,
              gradient: ringGradient,
              clay: clay,
            ),
          ),
          if (child != null) Center(child: child),
        ],
      ),
    );
  }
}

class _ClayProgressRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Gradient gradient;
  final ClayTheme clay;

  _ClayProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.gradient,
    required this.clay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track Paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.0) return;

    // Active Progress Arc with Gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweepAngle = 2 * math.pi * progress;

    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 2);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawArc(rect, 0, sweepAngle, false, progressPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClayProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor;
  }
}
