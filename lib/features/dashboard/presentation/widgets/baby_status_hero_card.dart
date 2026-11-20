import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/clay_typography.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/models/baby_profile.dart';
import '../../../../shared/models/vitals_telemetry.dart';
import '../../../../shared/widgets/clay/clay_card.dart';

enum BabyStatusVisualState { sleeping, awake, fussing, offline }

/// Redesigned Celestial Hero Card featuring an interactive 3D-tilt chunky clay moon,
/// emotional reassurance, dynamic status visuals, and responsive quick vitals strip.
class BabyStatusHeroCard extends StatefulWidget {
  final BabyProfile? baby;
  final String? babyName;
  final String? statusText;
  final Map<String, VitalsTelemetry>? telemetry;
  final VoidCallback? onTap;
  final bool isOffline;
  final bool isCradleOffline;
  final int? comfortScore;

  const BabyStatusHeroCard({
    super.key,
    this.baby,
    this.babyName,
    this.statusText,
    this.telemetry,
    this.onTap,
    this.isOffline = false,
    this.isCradleOffline = false,
    this.comfortScore,
  });

  @override
  State<BabyStatusHeroCard> createState() => _BabyStatusHeroCardState();
}

class _BabyStatusHeroCardState extends State<BabyStatusHeroCard>
    with SingleTickerProviderStateMixin {
  // 3D Tilt Drag physics
  double _tiltX = 0.0;
  double _tiltY = 0.0;

  late final AnimationController _resetController;
  Animation<Offset>? _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        )..addListener(() {
          if (_resetAnimation != null) {
            setState(() {
              _tiltX = _resetAnimation!.value.dx;
              _tiltY = _resetAnimation!.value.dy;
            });
          }
        });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _tiltX = (_tiltX - details.delta.dy * 0.004).clamp(-0.35, 0.35);
      _tiltY = (_tiltY + details.delta.dx * 0.004).clamp(-0.35, 0.35);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _resetAnimation =
        Tween<Offset>(begin: Offset(_tiltX, _tiltY), end: Offset.zero).animate(
          CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
        );
    _resetController.forward(from: 0.0);
  }

  BabyStatusVisualState _resolveVisualState() {
    if (widget.isOffline || widget.isCradleOffline) {
      return BabyStatusVisualState.offline;
    }

    if (widget.statusText != null) {
      final s = widget.statusText!.toLowerCase();
      if (s.contains('fuss') || s.contains('cry')) {
        return BabyStatusVisualState.fussing;
      }
      if (s.contains('sleep')) {
        return BabyStatusVisualState.sleeping;
      }
      if (s.contains('offline')) {
        return BabyStatusVisualState.offline;
      }
      return BabyStatusVisualState.awake;
    }

    final t = widget.telemetry;
    if (t == null || t.isEmpty) {
      return BabyStatusVisualState.sleeping;
    }

    final cryVal = t['cry_detection']?.value ?? 0.0;
    if (cryVal > 0) {
      return BabyStatusVisualState.fussing;
    }

    final sleepVal = t['sleep_stage']?.value ?? 0.0;
    if (sleepVal > 0) {
      return BabyStatusVisualState.sleeping;
    }

    final movementVal = t['movement_detection']?.value ?? 0.0;
    if (movementVal > 0) {
      return BabyStatusVisualState.awake;
    }

    return BabyStatusVisualState.awake;
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    final months = (difference.inDays / 30.4).floor();
    if (months < 1) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks weeks old';
    }
    if (months >= 12) {
      final years = (months / 12).floor();
      final remainingMonths = months % 12;
      if (remainingMonths == 0) {
        return '$years year${years > 1 ? 's' : ''} old';
      }
      return '$years yr $remainingMonths mo old';
    }
    return '$months months old';
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final state = _resolveVisualState();
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    final heartRate =
        widget.telemetry?['heart_rate']?.value.toInt().toString() ?? '--';
    final breathingRate =
        widget.telemetry?['breathing_rate']?.value.toInt().toString() ?? '--';
    final roomTemp =
        widget.telemetry?['room_temperature']?.value.toStringAsFixed(1) ??
        widget.telemetry?['body_temperature']?.value.toStringAsFixed(1) ??
        '--';
    final humidity =
        widget.telemetry?['humidity']?.value.toInt().toString() ?? '--';

    return ClayCard(
      onTap: widget.onTap,
      padding: const EdgeInsets.all(ClayGeometry.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Baby Name, Age & Interactive 3D Clay Moon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baby Metadata
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.baby?.name ?? widget.babyName ?? 'Baby',
                            style: ClayTypography.headlineMedium(
                              color: clay.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: ClayGeometry.space8),
                        Text(
                          (widget.baby?.gender.toLowerCase() == 'female')
                              ? '🌸'
                              : '⭐',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.baby != null
                          ? _calculateAge(widget.baby!.birthDate)
                          : 'Peaceful nursery',
                      style: ClayTypography.bodySmall(
                        color: clay.textSecondary,
                      ),
                    ),
                    const SizedBox(height: ClayGeometry.space12),
                    // Semantic Status Badge (Always uses Text + Icon + Color)
                    _buildStatusBadge(context, state, clay),
                  ],
                ),
              ),

              const SizedBox(width: ClayGeometry.space16),

              // Chunky 3D Tilt Clay Moon
              GestureDetector(
                onPanUpdate: reduceMotion ? null : _onPanUpdate,
                onPanEnd: reduceMotion ? null : _onPanEnd,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(reduceMotion ? 0.0 : _tiltX)
                    ..rotateY(reduceMotion ? 0.0 : _tiltY),
                  child: _ChunkyBabyMoon(state: state, clay: clay),
                ),
              ),
            ],
          ),

          const SizedBox(height: ClayGeometry.space16),

          // Vitals Telemetry Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: clay.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: clay.borderSubtle, width: 1),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildVitalItem(
                    icon: Icons.favorite_rounded,
                    iconColor: clay.danger,
                    value: heartRate,
                    unit: 'BPM',
                    clay: clay,
                  ),
                  _buildDivider(clay),
                  _buildVitalItem(
                    icon: Icons.air_rounded,
                    iconColor: clay.secondary,
                    value: breathingRate,
                    unit: '/min',
                    clay: clay,
                  ),
                  _buildDivider(clay),
                  _buildVitalItem(
                    icon: Icons.thermostat_rounded,
                    iconColor: clay.primary,
                    value: roomTemp == '--' ? '--' : '$roomTemp°C',
                    unit: 'Temp',
                    clay: clay,
                  ),
                  _buildDivider(clay),
                  _buildVitalItem(
                    icon: Icons.water_drop_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    value: humidity == '--' ? '--' : '$humidity%',
                    unit: 'Hum',
                    clay: clay,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(
    BuildContext context,
    BabyStatusVisualState state,
    ClayTheme clay,
  ) {
    IconData icon;
    Color fg;
    Color bg;
    String label;
    String subtitle;

    switch (state) {
      case BabyStatusVisualState.sleeping:
        icon = Icons.nightlight_round;
        fg = clay.secondary;
        bg = clay.secondary.withValues(alpha: 0.16);
        label = 'Sleeping Soundly';
        subtitle = 'Vitals stable & calm';
        break;

      case BabyStatusVisualState.awake:
        icon = Icons.wb_sunny_rounded;
        fg = clay.primary;
        bg = clay.primary.withValues(alpha: 0.16);
        label = 'Awake & Content';
        subtitle = 'Comfortable in cradle';
        break;

      case BabyStatusVisualState.fussing:
        icon = Icons.warning_amber_rounded;
        fg = clay.textDanger;
        bg = clay.danger.withValues(alpha: 0.16);
        label = 'Needs Attention';
        subtitle = 'Crying detected';
        break;

      case BabyStatusVisualState.offline:
        icon = Icons.wifi_off_rounded;
        fg = clay.textWarning;
        bg = clay.warning.withValues(alpha: 0.16);
        label = 'Cradle Offline';
        subtitle = 'Check cradle power & Wi-Fi';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.bodySmall(
                    color: clay.textSecondary,
                  ).copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(ClayTheme clay) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: clay.borderSubtle,
    );
  }

  Widget _buildVitalItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String unit,
    required ClayTheme clay,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: ClayTypography.titleMedium(color: clay.textPrimary),
            ),
            Text(
              unit,
              style: ClayTypography.bodySmall(
                color: clay.textSecondary,
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }
}

/// Chunky 3D Clay Moon featuring states:
/// - Sleeping: Closed eyes, soft blue glow.
/// - Awake: Warm peach glow.
/// - Fussing/crying: Gentle pulsing coral ring.
/// - Cradle offline: Dimmed appearance.
class _ChunkyBabyMoon extends StatefulWidget {
  final BabyStatusVisualState state;
  final ClayTheme clay;

  const _ChunkyBabyMoon({required this.state, required this.clay});

  @override
  State<_ChunkyBabyMoon> createState() => _ChunkyBabyMoonState();
}

class _ChunkyBabyMoonState extends State<_ChunkyBabyMoon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 88.0;
    List<BoxShadow> glowShadows;

    switch (widget.state) {
      case BabyStatusVisualState.sleeping:
        glowShadows = [
          BoxShadow(
            color: const Color(0xFF8EC5FC).withValues(alpha: 0.45),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ];
        break;

      case BabyStatusVisualState.awake:
        glowShadows = [
          BoxShadow(
            color: const Color(0xFFFFD89B).withValues(alpha: 0.55),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ];
        break;

      case BabyStatusVisualState.fussing:
        glowShadows = [
          BoxShadow(
            color: widget.clay.danger.withValues(alpha: 0.5),
            blurRadius: 22,
            spreadRadius: 3,
          ),
        ];
        break;

      case BabyStatusVisualState.offline:
        glowShadows = [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
          ),
        ];
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: glowShadows),
      child: CustomPaint(
        size: const Size(size, size),
        painter: _ChunkyMoonPainter(
          state: widget.state,
          clay: widget.clay,
          pulse: _pulseController.value,
        ),
      ),
    );
  }
}

class _ChunkyMoonPainter extends CustomPainter {
  final BabyStatusVisualState state;
  final ClayTheme clay;
  final double pulse;

  _ChunkyMoonPainter({
    required this.state,
    required this.clay,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Body Gradient
    LinearGradient bodyGradient;
    switch (state) {
      case BabyStatusVisualState.sleeping:
        bodyGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE2EBFC), Color(0xFFC7D7F9)],
        );
        break;
      case BabyStatusVisualState.awake:
        bodyGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3D6), Color(0xFFFFD580)],
        );
        break;
      case BabyStatusVisualState.fussing:
        bodyGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD3D5), Color(0xFFFF9EA2)],
        );
        break;
      case BabyStatusVisualState.offline:
        bodyGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0DFE8), Color(0xFFC5C3D4)],
        );
        break;
    }

    // Outer Pulsing Coral Ring for fussing/crying
    if (state == BabyStatusVisualState.fussing) {
      final ringPaint = Paint()
        ..color = clay.danger.withValues(alpha: 0.25 + 0.25 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5;
      canvas.drawCircle(center, radius + 2.0 + 2.0 * pulse, ringPaint);
    }

    // Base Moon Body
    final bodyPaint = Paint()
      ..shader = bodyGradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bodyPaint);

    // Inner bevel depth
    final bevelPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius * 0.92, bevelPaint);

    // Face features
    final faceColor = state == BabyStatusVisualState.offline
        ? const Color(0xFF757288)
        : const Color(0xFF3E3364);

    final facePaint = Paint()
      ..color = faceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    if (state == BabyStatusVisualState.sleeping) {
      // Closed curved sleeping eyes
      final leftEye = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(
              center.dx - radius * 0.35,
              center.dy - radius * 0.08,
            ),
            width: radius * 0.32,
            height: radius * 0.2,
          ),
          0,
          math.pi,
        );
      final rightEye = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(
              center.dx + radius * 0.35,
              center.dy - radius * 0.08,
            ),
            width: radius * 0.32,
            height: radius * 0.2,
          ),
          0,
          math.pi,
        );
      canvas.drawPath(leftEye, facePaint);
      canvas.drawPath(rightEye, facePaint);

      // Sweet closed smile
      final mouth = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + radius * 0.22),
            width: radius * 0.25,
            height: radius * 0.16,
          ),
          0.2,
          math.pi - 0.4,
        );
      canvas.drawPath(mouth, facePaint);
    } else if (state == BabyStatusVisualState.awake) {
      // Open round cheerful eyes
      final eyeFill = Paint()
        ..color = faceColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx - radius * 0.35, center.dy - radius * 0.08),
        3.5,
        eyeFill,
      );
      canvas.drawCircle(
        Offset(center.dx + radius * 0.35, center.dy - radius * 0.08),
        3.5,
        eyeFill,
      );

      // Happy open smile
      final mouth = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + radius * 0.2),
            width: radius * 0.3,
            height: radius * 0.24,
          ),
          0.1,
          math.pi - 0.2,
        );
      canvas.drawPath(mouth, facePaint);
    } else if (state == BabyStatusVisualState.fussing) {
      // Expressive sad eyes
      final leftEye = Path()
        ..moveTo(center.dx - radius * 0.45, center.dy - radius * 0.05)
        ..quadraticBezierTo(
          center.dx - radius * 0.32,
          center.dy - radius * 0.18,
          center.dx - radius * 0.2,
          center.dy - radius * 0.05,
        );
      final rightEye = Path()
        ..moveTo(center.dx + radius * 0.2, center.dy - radius * 0.05)
        ..quadraticBezierTo(
          center.dx + radius * 0.32,
          center.dy - radius * 0.18,
          center.dx + radius * 0.45,
          center.dy - radius * 0.05,
        );
      canvas.drawPath(leftEye, facePaint);
      canvas.drawPath(rightEye, facePaint);

      // Fussy little mouth
      final mouth = Path()
        ..addArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + radius * 0.25),
            width: radius * 0.22,
            height: radius * 0.18,
          ),
          math.pi + 0.3,
          math.pi - 0.6,
        );
      canvas.drawPath(mouth, facePaint);
    } else {
      // Offline: Neutral calm flat line eyes & mouth
      canvas.drawLine(
        Offset(center.dx - radius * 0.45, center.dy - radius * 0.08),
        Offset(center.dx - radius * 0.25, center.dy - radius * 0.08),
        facePaint,
      );
      canvas.drawLine(
        Offset(center.dx + radius * 0.25, center.dy - radius * 0.08),
        Offset(center.dx + radius * 0.45, center.dy - radius * 0.08),
        facePaint,
      );
      canvas.drawLine(
        Offset(center.dx - radius * 0.15, center.dy + radius * 0.22),
        Offset(center.dx + radius * 0.15, center.dy + radius * 0.22),
        facePaint,
      );
    }

    // Rosy Cheeks (for non-offline states)
    if (state != BabyStatusVisualState.offline) {
      final cheekPaint = Paint()
        ..color = const Color(0xFFFF9EA2).withValues(alpha: 0.45)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx - radius * 0.5, center.dy + radius * 0.16),
        radius * 0.14,
        cheekPaint,
      );
      canvas.drawCircle(
        Offset(center.dx + radius * 0.5, center.dy + radius * 0.16),
        radius * 0.14,
        cheekPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChunkyMoonPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.clay != clay ||
        oldDelegate.pulse != pulse;
  }
}
