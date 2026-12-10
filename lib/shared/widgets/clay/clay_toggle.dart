import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import 'clay_material.dart';

/// A chunky, tactile sculpted clay toggle switch with smooth spring slide
/// and haptic feedback.
class ClayToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;
  final Color? inactiveColor;
  final double width;
  final double height;

  const ClayToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.inactiveColor,
    this.width = 56.0,
    this.height = 34.0,
  });

  @override
  State<ClayToggle> createState() => _ClayToggleState();
}

class _ClayToggleState extends State<ClayToggle> {
  void _handleTap() {
    ClayMaterial.triggerHaptic();
    widget.onChanged(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final activeBg = widget.activeColor ?? clay.primary;
    final inactiveBg = widget.inactiveColor ?? clay.surfaceAlt;

    final knobSize = widget.height - 6.0;

    return Semantics(
      toggled: widget.value,
      button: true,
      child: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            color: widget.value ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(ClayGeometry.chipRadius),
            border: Border.all(
              color: widget.value ? Colors.transparent : clay.borderSubtle,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.value
                    ? activeBg.withValues(alpha: 0.35)
                    : Colors.black.withValues(alpha: 0.08),
                offset: const Offset(0, 3),
                blurRadius: 8,
              ),
            ],
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            alignment: widget.value
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              width: knobSize,
              height: knobSize,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Top specular highlight on knob
                  Positioned(
                    top: 2,
                    left: knobSize * 0.25,
                    right: knobSize * 0.25,
                    height: 1.5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
