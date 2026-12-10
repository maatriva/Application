import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';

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
  FormFieldState<String>? _fieldState;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
    widget.controller?.addListener(_handleControllerChange);
  }

  void _handleControllerChange() {
    if (widget.controller != null && _fieldState != null) {
      if (_fieldState!.value != widget.controller!.text) {
        _fieldState!.didChange(widget.controller!.text);
      }
    }
  }

  @override
  void didUpdateWidget(ClayTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChange);
      widget.controller?.addListener(_handleControllerChange);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FormField<String>(
      initialValue: widget.controller?.text ?? '',
      validator: widget.validator,
      builder: (FormFieldState<String> fieldState) {
        _fieldState = fieldState;
        final errorMsg = widget.errorText ?? fieldState.errorText;
        final hasError = errorMsg != null && errorMsg.isNotEmpty;

        final borderColor = hasError
            ? clay.danger
            : (_isFocused
                ? clay.primary
                : clay.secondary.withValues(alpha: 0.65));

        final bg = isDark ? clay.surfaceAlt : clay.surface;

        Widget? prefixWidget;
        if (widget.prefixIcon is IconData) {
          prefixWidget = Icon(
            widget.prefixIcon as IconData,
            size: 20,
            color: _isFocused ? clay.primary : clay.textSecondary,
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
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: clay.textPrimary,
                  ),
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
                        ? clay.primary.withValues(alpha: 0.20)
                        : (isDark
                            ? Colors.black.withValues(alpha: 0.25)
                            : clay.textPrimary.withValues(alpha: 0.05)),
                    offset: const Offset(0, 3),
                    blurRadius: _isFocused ? 8 : 4,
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
                onChanged: (val) {
                  fieldState.didChange(val);
                  widget.onChanged?.call(val);
                },
                onFieldSubmitted: widget.onSubmitted,
                enabled: widget.enabled,
                maxLines: widget.maxLines,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: clay.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: clay.textSecondary,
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
                    fontSize: 12,
                    color: clay.textSecondary,
                  ),
                ),
              ),
            ],
            if (hasError) ...[
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 15,
                      color: clay.danger,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        errorMsg,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: clay.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
