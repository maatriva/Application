import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import 'clay_material.dart';

/// A circular sculpted clay bubble with soft outer shadow, specular highlight,
/// and a minimum 48x48dp touch target.
class ClayIconBubble extends StatefulWidget {
  final dynamic icon;
  final VoidCallback? onTap;
  final double size;
  final double? iconSize;
  final Color? color;
  final Color? iconColor;
  final bool hasGlow;
  final String? tooltip;

  const ClayIconBubble({
    super.key,
    required this.icon,
    this.onTap,
    this.size = ClayGeometry.minTouchTarget,
    this.iconSize,
    this.color,
    this.iconColor,
    this.hasGlow = false,
    this.tooltip,
  });

  @override
  State<ClayIconBubble> createState() => _ClayIconBubbleState();
}

class _ClayIconBubbleState extends State<ClayIconBubble> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
    ClayMaterial.triggerHaptic();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInteractive = widget.onTap != null;

    final bg = widget.color ?? clay.surface;
    final shadows = _isPressed
        ? ClayMaterial.outerShadow(context, isPressed: true)
        : (widget.hasGlow
              ? clay.celestialGlow
              : ClayMaterial.outerShadow(context));

    Widget bubble = AnimatedScale(
      scale: _isPressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: shadows,
          border: ClayMaterial.rimLight(context),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Top specular highlight
            Positioned(
              top: 3,
              left: widget.size * 0.22,
              right: widget.size * 0.22,
              height: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.white.withValues(alpha: 0.6),
                      Colors.white.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: widget.icon is IconData
                  ? Icon(
                      widget.icon as IconData,
                      size: widget.iconSize ?? (widget.size * 0.48),
                      color:
                          widget.iconColor ??
                          (isDark ? Colors.white : clay.textPrimary),
                    )
                  : (widget.icon as Widget),
            ),
          ],
        ),
      ),
    );

    if (widget.tooltip != null) {
      bubble = Tooltip(message: widget.tooltip!, child: bubble);
    }

    if (!isInteractive) {
      return bubble;
    }

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: bubble,
    );
  }
}
