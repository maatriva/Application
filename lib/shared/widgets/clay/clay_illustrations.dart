import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';

/// Lightweight procedural CustomPainter illustrations for the Maatriva Celestial nursery.
/// Vector-sharp at any resolution, zero external asset weight, and GPU-rendered.

/// Chunky sculpted clay baby cradle.
class ClayCradleIllustration extends StatelessWidget {
  final double size;
  final Color? color;

  const ClayCradleIllustration({super.key, this.size = 80.0, this.color});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final cradleColor = color ?? clay.primary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClayCradlePainter(cradleColor: cradleColor, clay: clay),
      ),
    );
  }
}

class _ClayCradlePainter extends CustomPainter {
  final Color cradleColor;
  final ClayTheme clay;

  _ClayCradlePainter({required this.cradleColor, required this.clay});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Rocker base arc
    final rockerPaint = Paint()
      ..color = cradleColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.0, w * 0.06)
      ..strokeCap = StrokeCap.round;

    final rockerPath = Path()
      ..moveTo(w * 0.15, h * 0.85)
      ..quadraticBezierTo(w * 0.5, h * 0.98, w * 0.85, h * 0.85);
    canvas.drawPath(rockerPath, rockerPaint);

    // Cradle body (tub)
    final bodyPaint = Paint()
      ..color = cradleColor
      ..style = PaintingStyle.fill;

    final bodyPath = Path()
      ..moveTo(w * 0.2, h * 0.45)
      ..lineTo(w * 0.8, h * 0.45)
      ..lineTo(w * 0.72, h * 0.75)
      ..quadraticBezierTo(w * 0.5, h * 0.80, w * 0.28, h * 0.75)
      ..close();

    canvas.drawPath(bodyPath, bodyPaint);

    // Soft canopy dome
    final canopyPaint = Paint()
      ..color = clay.secondary
      ..style = PaintingStyle.fill;

    final canopyPath = Path()
      ..moveTo(w * 0.2, h * 0.45)
      ..quadraticBezierTo(w * 0.22, h * 0.18, w * 0.5, h * 0.2)
      ..quadraticBezierTo(w * 0.42, h * 0.45, w * 0.2, h * 0.45);
    canvas.drawPath(canopyPath, canopyPaint);

    // Specular gloss arc on body
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(w * 0.25, h * 0.48),
      Offset(w * 0.75, h * 0.48),
      glossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ClayCradlePainter oldDelegate) =>
      oldDelegate.cradleColor != cradleColor;
}

/// Chunky sculpted baby milk bottle.
class ClayBottleIllustration extends StatelessWidget {
  final double size;
  final Color? color;

  const ClayBottleIllustration({super.key, this.size = 80.0, this.color});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final bottleColor = color ?? clay.secondary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClayBottlePainter(bottleColor: bottleColor, clay: clay),
      ),
    );
  }
}

class _ClayBottlePainter extends CustomPainter {
  final Color bottleColor;
  final ClayTheme clay;

  _ClayBottlePainter({required this.bottleColor, required this.clay});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Teat (soft peach dome)
    final teatPaint = Paint()
      ..color = const Color(0xFFFFCCAA)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.2), w * 0.12, teatPaint);

    // Collar ring
    final collarPaint = Paint()
      ..color = clay.primary
      ..style = PaintingStyle.fill;
    final collarRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.28),
        width: w * 0.42,
        height: h * 0.1,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(collarRRect, collarPaint);

    // Bottle body
    final bodyPaint = Paint()
      ..color = bottleColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.46,
        height: h * 0.58,
      ),
      const Radius.circular(16),
    );
    canvas.drawRRect(bodyRRect, bodyPaint);

    // Measurement ticks
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int i = 0; i < 3; i++) {
      final y = h * (0.48 + i * 0.1);
      canvas.drawLine(Offset(w * 0.35, y), Offset(w * 0.46, y), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ClayBottlePainter oldDelegate) =>
      oldDelegate.bottleColor != bottleColor;
}

/// Chunky 3D clay heart with warm glow.
class ClayHeartIllustration extends StatelessWidget {
  final double size;
  final Color? color;

  const ClayHeartIllustration({super.key, this.size = 64.0, this.color});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final heartColor = color ?? clay.danger;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ClayHeartPainter(heartColor: heartColor)),
    );
  }
}

class _ClayHeartPainter extends CustomPainter {
  final Color heartColor;

  _ClayHeartPainter({required this.heartColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, h * 0.82);
    path.cubicTo(w * 0.12, h * 0.55, w * 0.05, h * 0.22, w * 0.3, h * 0.22);
    path.cubicTo(w * 0.44, h * 0.22, w * 0.5, h * 0.38, w * 0.5, h * 0.38);
    path.cubicTo(w * 0.5, h * 0.38, w * 0.56, h * 0.22, w * 0.7, h * 0.22);
    path.cubicTo(w * 0.95, h * 0.22, w * 0.88, h * 0.55, w * 0.5, h * 0.82);
    path.close();

    // Drop shadow
    final shadowPaint = Paint()
      ..color = heartColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Body
    final bodyPaint = Paint()
      ..color = heartColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, bodyPaint);

    // Specular highlight on left lobe
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.32, h * 0.35), w * 0.1, glossPaint);
  }

  @override
  bool shouldRepaint(covariant _ClayHeartPainter oldDelegate) =>
      oldDelegate.heartColor != heartColor;
}

/// Playful sculpted clay music notes with sparkle.
class ClayMusicNoteIllustration extends StatelessWidget {
  final double size;
  final Color? color;

  const ClayMusicNoteIllustration({super.key, this.size = 64.0, this.color});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final noteColor = color ?? clay.secondary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClayMusicNotePainter(noteColor: noteColor, clay: clay),
      ),
    );
  }
}

class _ClayMusicNotePainter extends CustomPainter {
  final Color noteColor;
  final ClayTheme clay;

  _ClayMusicNotePainter({required this.noteColor, required this.clay});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = noteColor
      ..style = PaintingStyle.fill;

    // Note heads
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.3, h * 0.75),
        width: w * 0.28,
        height: h * 0.2,
      ),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.72, h * 0.65),
        width: w * 0.28,
        height: h * 0.2,
      ),
      paint,
    );

    // Stems & Beam
    final stemPaint = Paint()
      ..color = noteColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.0, w * 0.08)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.4, h * 0.75),
      Offset(w * 0.4, h * 0.25),
      stemPaint,
    );
    canvas.drawLine(
      Offset(w * 0.82, h * 0.65),
      Offset(w * 0.82, h * 0.18),
      stemPaint,
    );
    canvas.drawLine(
      Offset(w * 0.38, h * 0.25),
      Offset(w * 0.84, h * 0.18),
      stemPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ClayMusicNotePainter oldDelegate) =>
      oldDelegate.noteColor != noteColor;
}

/// Luna the Celestial Owl Mascot - tactile friendly baby guardian.
class ClayLunaMascotIllustration extends StatelessWidget {
  final double size;

  const ClayLunaMascotIllustration({super.key, this.size = 96.0});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ClayLunaPainter(clay: clay)),
    );
  }
}

class _ClayLunaPainter extends CustomPainter {
  final ClayTheme clay;

  _ClayLunaPainter({required this.clay});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.38;

    // Body
    final bodyPaint = Paint()
      ..color = clay.secondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c, r, bodyPaint);

    // Sweet ears
    final earPaint = Paint()
      ..color = clay.secondary
      ..style = PaintingStyle.fill;

    final leftEar = Path()
      ..moveTo(c.dx - r * 0.7, c.dy - r * 0.6)
      ..lineTo(c.dx - r * 0.4, c.dy - r * 1.1)
      ..lineTo(c.dx - r * 0.1, c.dy - r * 0.8)
      ..close();
    canvas.drawPath(leftEar, earPaint);

    final rightEar = Path()
      ..moveTo(c.dx + r * 0.7, c.dy - r * 0.6)
      ..lineTo(c.dx + r * 0.4, c.dy - r * 1.1)
      ..lineTo(c.dx + r * 0.1, c.dy - r * 0.8)
      ..close();
    canvas.drawPath(rightEar, earPaint);

    // Warm belly
    final bellyPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + r * 0.28),
        width: r * 1.1,
        height: r * 0.9,
      ),
      bellyPaint,
    );

    // Big loving eyes
    final eyeBgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final pupilPaint = Paint()
      ..color = const Color(0xFF2E2A5C)
      ..style = PaintingStyle.fill;
    final glintPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Left eye
    canvas.drawCircle(
      Offset(c.dx - r * 0.38, c.dy - r * 0.12),
      r * 0.3,
      eyeBgPaint,
    );
    canvas.drawCircle(
      Offset(c.dx - r * 0.38, c.dy - r * 0.12),
      r * 0.18,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(c.dx - r * 0.44, c.dy - r * 0.18),
      r * 0.07,
      glintPaint,
    );

    // Right eye
    canvas.drawCircle(
      Offset(c.dx + r * 0.38, c.dy - r * 0.12),
      r * 0.3,
      eyeBgPaint,
    );
    canvas.drawCircle(
      Offset(c.dx + r * 0.38, c.dy - r * 0.12),
      r * 0.18,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(c.dx + r * 0.32, c.dy - r * 0.18),
      r * 0.07,
      glintPaint,
    );

    // Peach beak
    final beakPaint = Paint()
      ..color = clay.primary
      ..style = PaintingStyle.fill;
    final beakPath = Path()
      ..moveTo(c.dx - r * 0.12, c.dy + r * 0.08)
      ..lineTo(c.dx + r * 0.12, c.dy + r * 0.08)
      ..lineTo(c.dx, c.dy + r * 0.25)
      ..close();
    canvas.drawPath(beakPath, beakPaint);
  }

  @override
  bool shouldRepaint(covariant _ClayLunaPainter oldDelegate) => false;
}

// Convenient procedural aliases
typedef ProceduralCradle = ClayCradleIllustration;
typedef ProceduralBottle = ClayBottleIllustration;
typedef ProceduralHeart = ClayHeartIllustration;
typedef ProceduralMusicNote = ClayMusicNoteIllustration;
typedef ProceduralLunaMascot = ClayLunaMascotIllustration;
