import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import '../../../core/theme/motion_provider.dart';
import '../../clay/celestial_elements.dart';
import 'clay_button.dart';

enum MilestoneType { firstPairing, firstFullNight, sevenNightStreak }

/// Star-burst celebration overlay celebrating milestone achievements
/// (First pairing, First full night, 7-night streak).
class StarBurstConfetti extends StatefulWidget {
  final MilestoneType milestone;
  final VoidCallback? onDismiss;

  const StarBurstConfetti({super.key, required this.milestone, this.onDismiss});

  /// Static helper to trigger a milestone celebration dialog
  static Future<void> show({
    required BuildContext context,
    required MilestoneType milestone,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) => StarBurstConfetti(
        milestone: milestone,
        onDismiss: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  State<StarBurstConfetti> createState() => _StarBurstConfettiState();
}

class _StarBurstConfettiState extends State<StarBurstConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    final rng = math.Random();
    _particles = List.generate(28, (i) {
      final angle = (i / 28) * 2 * math.pi + (rng.nextDouble() * 0.3 - 0.15);
      final speed = 80.0 + rng.nextDouble() * 120.0;
      return _ConfettiParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 8.0 + rng.nextDouble() * 12.0,
        rotationSpeed: (rng.nextDouble() - 0.5) * 6,
      );
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _title {
    switch (widget.milestone) {
      case MilestoneType.firstPairing:
        return 'Cradle Connected! ✨';
      case MilestoneType.firstFullNight:
        return 'First Full Night! 🌙';
      case MilestoneType.sevenNightStreak:
        return '7-Night Sleep Streak! 🌟';
    }
  }

  String get _subtitle {
    switch (widget.milestone) {
      case MilestoneType.firstPairing:
        return 'Your smart cradle is paired and actively keeping baby safe.';
      case MilestoneType.firstFullNight:
        return 'Baby Arya slept through the night with peaceful vitals.';
      case MilestoneType.sevenNightStreak:
        return 'A full week of healthy, restful sleep routines established.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Confetti particles
          if (!reduceMotion)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final opacity = (1.0 - t).clamp(0.0, 1.0);

                return Positioned.fill(
                  child: Opacity(
                    opacity: opacity,
                    child: CustomPaint(
                      painter: _ConfettiPainter(
                        particles: _particles,
                        progress: t,
                        starColor: clay.moonGold,
                      ),
                    ),
                  ),
                );
              },
            ),

          // Central Celebratory Card
          Container(
            padding: const EdgeInsets.all(ClayGeometry.space24),
            decoration: BoxDecoration(
              color: clay.surface,
              gradient: clay.surfaceGradient,
              borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
              border: Border.all(color: clay.borderSubtle, width: 2),
              boxShadow: clay.celestialGlow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClayMoon(size: 80, showGlow: true, showFace: true),
                const SizedBox(height: ClayGeometry.space16),
                Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: ClayTypography.headlineMedium(color: clay.textPrimary),
                ),
                const SizedBox(height: ClayGeometry.space8),
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: ClayTypography.bodyMedium(color: clay.textSecondary),
                ),
                const SizedBox(height: ClayGeometry.space24),
                ClayButton(
                  width: double.infinity,
                  label: 'Wonderful!',
                  onPressed:
                      widget.onDismiss ?? () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiParticle {
  final double vx;
  final double vy;
  final double size;
  final double rotationSpeed;

  const _ConfettiParticle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotationSpeed,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;
  final Color starColor;
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  _ConfettiPainter({
    required this.particles,
    required this.progress,
    required this.starColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    _paint.color = starColor;

    for (final p in particles) {
      final x = c.dx + p.vx * progress;
      final y =
          c.dy + p.vy * progress + (progress * progress * 80.0); // Gravity
      canvas.drawCircle(Offset(x, y), p.size * (1.0 - progress * 0.4), _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
