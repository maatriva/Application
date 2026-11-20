import 'package:flutter/material.dart';
import '../../core/theme/clay_theme.dart';

/// A sculpted clay container with dual-layer shadows, rounded geometry (28dp),
/// and an optional glossy surface gradient.
class ClayCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final double borderRadius;
  final bool enableGlossyHighlight;
  final Border? border;
  final double? width;
  final double? height;

  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ClayGeometry.space16),
    this.margin,
    this.onTap,
    this.color,
    this.gradient,
    this.borderRadius = ClayGeometry.cardRadius,
    this.enableGlossyHighlight = true,
    this.border,
    this.width,
    this.height,
  });

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isInteractive = widget.onTap != null;

    final cardBg = widget.gradient ??
        (widget.color != null
            ? null
            : clay.surfaceGradient);

    final shadows = _isPressed ? clay.clayPressedShadow : clay.clayCardShadow;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: widget.color ?? (widget.gradient == null ? clay.cardBackground : null),
        gradient: cardBg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: shadows,
        border: widget.border ??
            Border.all(
              color: clay.borderSubtle,
              width: 1,
            ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            // Optional glossy specular highlight at top
            if (widget.enableGlossyHighlight)
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                height: 2,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: widget.padding ?? EdgeInsets.zero,
              child: widget.child,
            ),
          ],
        ),
      ),
    );

    if (!isInteractive) {
      return content;
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}
