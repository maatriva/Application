import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/clay_theme.dart';

/// Central styling and decorative definitions for the Celestial Clay material layer.
///
/// Material specifications:
/// 1. Soft outer shadow: offset ~(0, 10), blur ~24, tinted with surface hue (avoids generic grey/black).
/// 2. Top-left inner highlight: ~55% white opacity.
/// 3. Bottom-right inner shade: ~12% opacity.
/// 4. 1.5px translucent rim light border.
/// 5. Subtle diagonal gradient fill.
class ClayMaterial {
  ClayMaterial._();

  /// Standard outer clay shadow tinted with surface hue.
  static List<BoxShadow> outerShadow(
    BuildContext context, {
    bool isPressed = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clay = ClayTheme.of(context);

    if (isPressed) {
      return [
        BoxShadow(
          color: isDark
              ? const Color(0xFF0C091A).withValues(alpha: 0.8)
              : clay.primary.withValues(alpha: 0.2),
          offset: const Offset(0, 3),
          blurRadius: 8,
          spreadRadius: 0,
        ),
      ];
    }

    return [
      BoxShadow(
        color: isDark
            ? const Color(0xFF0A0717).withValues(alpha: 0.65)
            : const Color(0xFFD9B99E).withValues(alpha: 0.38),
        offset: const Offset(0, 10),
        blurRadius: 24,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: isDark
            ? const Color(0xFF433678).withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.75),
        offset: const Offset(-2, -3),
        blurRadius: 8,
        spreadRadius: 0,
      ),
    ];
  }

  /// Translucent 1.5px rim light border.
  static Border rimLight(BuildContext context, {Color? customColor}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rimColor =
        customColor ??
        (isDark
            ? const Color(0xFF5D4E9E).withValues(alpha: 0.45)
            : Colors.white.withValues(alpha: 0.65));

    return Border.all(color: rimColor, width: 1.5);
  }

  /// Subtle diagonal gradient fill based on clay surface.
  static Gradient surfaceGradient(BuildContext context, {Color? baseColor}) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (baseColor != null) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          baseColor.withValues(alpha: isDark ? 0.95 : 1.0),
          baseColor.withValues(alpha: isDark ? 0.85 : 0.92),
        ],
      );
    }

    return clay.surfaceGradient;
  }

  /// Helper to trigger tactile light haptic feedback safely.
  static void triggerHaptic() {
    HapticFeedback.lightImpact().catchError((_) {});
  }
}

/// An interactive clay container that applies the 5-layer material styling,
/// spring scale (0.97), shadow compression, and haptic feedback.
class ClayMaterialSurface extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? color;
  final Gradient? gradient;
  final Border? border;
  final bool enabled;
  final bool showHighlight;

  const ClayMaterialSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = ClayGeometry.cardRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.color,
    this.gradient,
    this.border,
    this.enabled = true,
    this.showHighlight = true,
  });

  @override
  State<ClayMaterialSurface> createState() => _ClayMaterialSurfaceState();
}

class _ClayMaterialSurfaceState extends State<ClayMaterialSurface> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails _) {
    if (!widget.enabled || widget.onTap == null) return;
    setState(() => _isPressed = true);
    ClayMaterial.triggerHaptic();
  }

  void _onTapUp(TapUpDetails _) {
    if (!widget.enabled || widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    if (!widget.enabled || widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isInteractive = widget.enabled && widget.onTap != null;

    final bgGradient =
        widget.gradient ??
        (widget.color != null ? null : ClayMaterial.surfaceGradient(context));

    final decoration = BoxDecoration(
      color: widget.color ?? (bgGradient == null ? clay.surface : null),
      gradient: bgGradient,
      borderRadius: BorderRadius.circular(widget.borderRadius),
      boxShadow: ClayMaterial.outerShadow(context, isPressed: _isPressed),
      border: widget.border ?? ClayMaterial.rimLight(context),
    );

    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      decoration: decoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            // Layer 2: Top-left inner highlight (approx 55% white opacity)
            if (widget.showHighlight)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 2.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.1),
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                ),
              ),

            // Layer 3: Bottom-right inner shade (approx 12% opacity)
            if (widget.showHighlight)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 2.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.0),
                        Colors.black.withValues(alpha: 0.12),
                        Colors.black.withValues(alpha: 0.0),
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
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}
