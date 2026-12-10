import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_material.dart';

/// A sculpted stadium-shaped clay chip (999dp radius) for filtering,
/// status indications, and interactive choices.
class ClayChip extends StatefulWidget {
  final String label;
  final dynamic icon;
  final bool isSelected;
  final dynamic onSelected;
  final VoidCallback? onDelete;
  final Color? activeColor;
  final EdgeInsetsGeometry padding;

  const ClayChip({
    super.key,
    required this.label,
    this.icon,
    this.isSelected = false,
    this.onSelected,
    this.onDelete,
    this.activeColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: ClayGeometry.space16,
      vertical: ClayGeometry.space8,
    ),
  });

  @override
  State<ClayChip> createState() => _ClayChipState();
}

class _ClayChipState extends State<ClayChip> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails _) {
    if (widget.onSelected == null) return;
    setState(() => _isPressed = true);
    ClayMaterial.triggerHaptic();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onSelected == null) return;
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    if (widget.onSelected == null) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isInteractive = widget.onSelected != null;

    final Color bg = widget.isSelected
        ? (widget.activeColor ?? clay.primary)
        : clay.surfaceAlt;

    final Color fg = widget.isSelected ? clay.onPrimary : clay.textPrimary;

    return Semantics(
      button: isInteractive,
      selected: widget.isSelected,
      label: widget.label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: ClayGeometry.minTouchTarget,
        ),
        child: GestureDetector(
          onTapDown: isInteractive ? _onTapDown : null,
          onTapUp: isInteractive ? _onTapUp : null,
          onTapCancel: isInteractive ? _onTapCancel : null,
          onTap: isInteractive
              ? () {
                  if (widget.onSelected is ValueChanged<bool>) {
                    (widget.onSelected as ValueChanged<bool>)(
                      !widget.isSelected,
                    );
                  } else if (widget.onSelected is VoidCallback) {
                    (widget.onSelected as VoidCallback)();
                  }
                }
              : null,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: _isPressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(ClayGeometry.chipRadius),
                border: Border.all(
                  color: widget.isSelected
                      ? Colors.transparent
                      : clay.borderSubtle,
                  width: 1.5,
                ),
                boxShadow: widget.isSelected
                    ? ClayMaterial.outerShadow(context, isPressed: _isPressed)
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    if (widget.icon is IconData)
                      Icon(widget.icon as IconData, size: 16, color: fg)
                    else if (widget.icon is Widget)
                      widget.icon as Widget,
                    const SizedBox(width: ClayGeometry.space8),
                  ],
                  Text(
                    widget.label,
                    style: ClayTypography.labelMedium(color: fg),
                  ),
                  if (widget.onDelete != null) ...[
                    const SizedBox(width: ClayGeometry.space8),
                    GestureDetector(
                      onTap: widget.onDelete,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: fg.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
