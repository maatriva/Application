import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';

/// A sculpted Celestial Clay input text field with 24dp rounded corners,
/// subtle inner shade, and focus transition.
class ClayTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final dynamic prefixIcon;
  final dynamic suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final int maxLines;

  const ClayTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.autofillHints,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.enabled = true,
    this.maxLines = 1,
  });

  @override
  State<ClayTextField> createState() => _ClayTextFieldState();
}

class _ClayTextFieldState extends State<ClayTextField> {
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final borderColor = hasError
        ? clay.danger
        : (_isFocused ? clay.primary : clay.borderSubtle);

    final bg = isDark ? clay.surfaceAlt : const Color(0xFFFFFDFC);

    Widget? prefixWidget;
    if (widget.prefixIcon is IconData) {
      prefixWidget = Icon(
        widget.prefixIcon as IconData,
        size: 20,
        color: clay.textSecondary,
      );
    } else if (widget.prefixIcon is Widget) {
      prefixWidget = widget.prefixIcon as Widget;
    }

    Widget? suffixWidget;
    if (widget.suffixIcon is IconData) {
      suffixWidget = Icon(
        widget.suffixIcon as IconData,
        size: 20,
        color: clay.textSecondary,
      );
    } else if (widget.suffixIcon is Widget) {
      suffixWidget = widget.suffixIcon as Widget;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              widget.label!,
              style: ClayTypography.labelMedium(color: clay.textPrimary),
            ),
          ),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(ClayGeometry.buttonRadius),
            border: Border.all(
              color: borderColor,
              width: _isFocused ? 2.0 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isFocused
                    ? clay.primary.withValues(alpha: 0.22)
                    : Colors.black.withValues(alpha: 0.04),
                offset: const Offset(0, 3),
                blurRadius: _isFocused ? 10 : 4,
              ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            autofillHints: widget.autofillHints,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            validator: widget.validator,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            style: ClayTypography.bodyMedium(color: clay.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              hintText: widget.hintText,
              hintStyle: ClayTypography.bodyMedium(
                color: clay.textSecondary.withValues(alpha: 0.65),
              ),
              prefixIcon: prefixWidget != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: prefixWidget,
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: ClayGeometry.minTouchTarget,
              ),
              suffixIcon: suffixWidget != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: suffixWidget,
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: ClayGeometry.minTouchTarget,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (widget.helperText != null && !hasError) ...[
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 4),
            child: Text(
              widget.helperText!,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11.5,
                color: clay.textSecondary,
              ),
            ),
          ),
        ],
        if (hasError) ...[
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 4),
            child: Text(
              widget.errorText!,
              style: ClayTypography.bodySmall(color: clay.danger),
            ),
          ),
        ],
      ],
    );
  }
}
