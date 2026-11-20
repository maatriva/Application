import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import 'clay_material.dart';

/// A sculpted Celestial Clay slider featuring an organic rounded track
/// and a chunky tactile thumb with specular highlights.
class ClaySlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final Color? activeColor;
  final Color? inactiveColor;

  const ClaySlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final aColor = activeColor ?? clay.primary;
    final inColor = inactiveColor ?? clay.surfaceAlt;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ClayGeometry.minTouchTarget),
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 12.0,
          activeTrackColor: aColor,
          inactiveTrackColor: inColor,
          thumbColor: Colors.white,
          overlayColor: aColor.withValues(alpha: 0.16),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 24.0),
          trackShape: const RoundedRectSliderTrackShape(),
          thumbShape: _ClaySliderThumbShape(thumbRadius: 14.0, clay: clay),
          tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2.0),
          activeTickMarkColor: Colors.white.withValues(alpha: 0.7),
          inactiveTickMarkColor: clay.borderSubtle,
        ),
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: (val) {
            ClayMaterial.triggerHaptic();
            onChanged(val);
          },
          onChangeEnd: onChangeEnd,
        ),
      ),
    );
  }
}

class _ClaySliderThumbShape extends SliderComponentShape {
  final double thumbRadius;
  final ClayTheme clay;

  const _ClaySliderThumbShape({required this.thumbRadius, required this.clay});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // Drop shadow under thumb
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(center + const Offset(0, 3), thumbRadius, shadowPaint);

    // Clay thumb body
    final thumbPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, thumbRadius, thumbPaint);

    // Rim border
    final rimPaint = Paint()
      ..color = clay.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, thumbRadius, rimPaint);

    // Center accent dot
    final dotPaint = Paint()
      ..color = clay.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, thumbRadius * 0.35, dotPaint);

    // Top specular gloss arc
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      center + Offset(0, -thumbRadius * 0.45),
      thumbRadius * 0.25,
      highlightPaint,
    );
  }
}
