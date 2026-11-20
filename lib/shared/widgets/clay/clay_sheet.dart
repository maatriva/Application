import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import 'clay_material.dart';

/// A sculpted Celestial Clay bottom sheet container with 32dp top radius,
/// pill grabber handle, and surface gradient.
class ClaySheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showHandle;

  const ClaySheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ClayGeometry.space24),
    this.showHandle = true,
  });

  /// Static helper to display a modal bottom sheet styled with ClaySheet.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClaySheet(child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: clay.surface,
        gradient: clay.surfaceGradient,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ClayGeometry.sheetRadius),
        ),
        border: Border(
          top: BorderSide(
            color: clay.borderSubtle,
            width: 1.5,
          ),
        ),
        boxShadow: ClayMaterial.outerShadow(context),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHandle) ...[
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: ClayGeometry.space16),
                    decoration: BoxDecoration(
                      color: clay.textSecondary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
