import 'package:flutter/material.dart';
import '../../core/theme/clay_theme.dart';
import '../../core/theme/clay_typography.dart';

enum ClayButtonVariant { primary, secondary, outline, danger, ghost }

/// A tactile sculpted clay button featuring gentle press feedback,
/// 24dp rounded corners, and a minimum 48x48dp touch target for accessibility.
class ClayButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? label;
  final Widget? icon;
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
    this.icon,
    this.variant = ClayButtonVariant.primary,
    this.isLoading = false,
    this.width,
    this.height = ClayGeometry.minTouchTarget,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  }) : assert(
         child != null || label != null,
         'Either child or label must be provided.',
       );

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    Color background;
    Gradient? gradient;
    Color foreground;
    Border? border;
    List<BoxShadow> shadows = const [];

    switch (widget.variant) {
      case ClayButtonVariant.primary:
        gradient = isEnabled ? clay.primaryGradient : null;
        background = isEnabled
            ? clay.primary
            : clay.primary.withValues(alpha: 0.5);
        foreground = clay.onPrimary;
        shadows = isEnabled
            ? (_isPressed ? clay.clayPressedShadow : clay.clayButtonShadow)
            : const [];
        break;

      case ClayButtonVariant.secondary:
        background = isEnabled
            ? clay.secondary
            : clay.secondary.withValues(alpha: 0.5);
        foreground = clay.onSecondary;
        shadows = isEnabled
            ? (_isPressed ? clay.clayPressedShadow : clay.clayButtonShadow)
            : const [];
        break;

      case ClayButtonVariant.outline:
        background = Colors.transparent;
        foreground = clay.textPrimary;
        border = Border.all(color: clay.primary, width: 2);
        shadows = const [];
        break;

      case ClayButtonVariant.danger:
        background = isEnabled
            ? clay.danger
            : clay.danger.withValues(alpha: 0.5);
        foreground = Colors.white;
        shadows = isEnabled
            ? (_isPressed ? clay.clayPressedShadow : clay.clayButtonShadow)
            : const [];
        break;

      case ClayButtonVariant.ghost:
        background = Colors.transparent;
        foreground = clay.textPrimary;
        shadows = const [];
        break;
    }

    Widget content;
    if (widget.isLoading) {
      content = SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(foreground),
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
            widget.icon!,
            const SizedBox(width: ClayGeometry.space8),
          ],
          Flexible(
            child: Text(
              widget.label!,
              style: ClayTypography.labelLarge(color: foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: ClayGeometry.minTouchTarget,
        minHeight: widget.height < ClayGeometry.minTouchTarget
            ? ClayGeometry.minTouchTarget
            : widget.height,
      ),
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: isEnabled
            ? () => setState(() => _isPressed = false)
            : null,
        onTap: isEnabled ? widget.onPressed : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            width: widget.width,
            height: widget.height,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: gradient == null ? background : null,
              gradient: gradient,
              borderRadius: BorderRadius.circular(ClayGeometry.buttonRadius),
              border: border,
              boxShadow: shadows,
            ),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
