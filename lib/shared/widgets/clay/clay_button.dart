import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_material.dart';

enum ClayButtonVariant { primary, secondary, ghost, danger }

/// A tactile sculpted clay button featuring 24dp rounded corners,
/// minimum 48x48dp touch target, and smooth spring press animation.
class ClayButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? label;
  final String? text;
  final dynamic icon;
  final ClayButtonVariant variant;
  final bool isLoading;
  final double? width;
  final double height;
  final EdgeInsetsGeometry padding;

  const ClayButton({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.text,
    this.icon,
    this.variant = ClayButtonVariant.primary,
    this.isLoading = false,
    this.width,
    this.height = ClayGeometry.minTouchTarget,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  }) : assert(
         child != null || label != null || text != null,
         'Either child, label, or text must be provided.',
       );

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails _) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _isPressed = true);
    ClayMaterial.triggerHaptic();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    Color bg;
    Gradient? gradient;
    Color fg;
    Border? border;
    List<BoxShadow> shadows = const [];

    switch (widget.variant) {
      case ClayButtonVariant.primary:
        gradient = isEnabled ? clay.primaryGradient : null;
        bg = isEnabled ? clay.primary : clay.primary.withValues(alpha: 0.45);
        fg = clay.onPrimary;
        shadows = isEnabled
            ? ClayMaterial.outerShadow(context, isPressed: _isPressed)
            : const [];
        border = ClayMaterial.rimLight(context);
        break;

      case ClayButtonVariant.secondary:
        bg = isEnabled
            ? clay.secondary
            : clay.secondary.withValues(alpha: 0.45);
        fg = clay.onSecondary;
        shadows = isEnabled
            ? ClayMaterial.outerShadow(context, isPressed: _isPressed)
            : const [];
        border = ClayMaterial.rimLight(context);
        break;

      case ClayButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isEnabled
            ? clay.textPrimary
            : clay.textSecondary.withValues(alpha: 0.5);
        shadows = const [];
        border = null;
        break;

      case ClayButtonVariant.danger:
        bg = isEnabled ? clay.danger : clay.danger.withValues(alpha: 0.45);
        fg = Colors.white;
        shadows = isEnabled
            ? ClayMaterial.outerShadow(context, isPressed: _isPressed)
            : const [];
        border = ClayMaterial.rimLight(
          context,
          customColor: Colors.white.withValues(alpha: 0.35),
        );
        break;
    }

    Widget content;
    if (widget.isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(fg),
        ),
      );
    } else if (widget.child != null) {
      content = widget.child!;
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            if (widget.icon is IconData)
              Icon(widget.icon as IconData, size: 20, color: fg)
            else if (widget.icon is Widget)
              widget.icon as Widget,
            const SizedBox(width: ClayGeometry.space8),
          ],
          Flexible(
            child: Text(
              widget.label ?? widget.text ?? '',
              style: ClayTypography.labelLarge(color: fg),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    final double effectiveHeight = widget.height < ClayGeometry.minTouchTarget
        ? ClayGeometry.minTouchTarget
        : widget.height;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: ClayGeometry.minTouchTarget,
          minHeight: effectiveHeight,
        ),
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: isEnabled ? widget.onPressed : null,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: _isPressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              width: widget.width,
              height: widget.height,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: gradient == null ? bg : null,
                gradient: gradient,
                borderRadius: BorderRadius.circular(ClayGeometry.buttonRadius),
                border: border,
                boxShadow: shadows,
              ),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
