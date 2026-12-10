import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import 'clay_material.dart';

/// A sculpted Celestial Clay card with 28dp radius, 5-layer material styling,
/// and smooth interactive spring press behavior.
class ClayCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Color? surfaceColor;
  final double? elevation;
  final Gradient? gradient;
  final double borderRadius;
  final bool enableHighlight;
  final Border? border;
  final double? width;
  final double? height;
  final bool enabled;

  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ClayGeometry.space16),
    this.margin,
    this.onTap,
    this.color,
    this.surfaceColor,
    this.elevation,
    this.gradient,
    this.borderRadius = ClayGeometry.cardRadius,
    this.enableHighlight = true,
    this.border,
    this.width,
    this.height,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClayMaterialSurface(
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      onTap: onTap,
      color: color ?? surfaceColor,
      gradient: gradient,
      border: border,
      width: width,
      height: height,
      enabled: enabled,
      showHighlight: enableHighlight,
      child: child,
    );
  }
}
