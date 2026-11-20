import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';

/// A sculpted Celestial Clay App Bar featuring organic rounded bottom contours,
/// translucent rim light, and high-contrast typography.
class ClayAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final double elevation;
  final double height;

  const ClayAppBar({
    super.key,
    this.title,
    this.titleText,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.elevation = 0,
    this.height = 64.0,
  }) : assert(title != null || titleText != null || leading != null, 'Provide title or titleText');

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final canPop = Navigator.of(context).canPop();

    Widget? leadingWidget = leading;
    if (leadingWidget == null && automaticallyImplyLeading && canPop) {
      leadingWidget = IconButton(
        icon: Icon(Icons.arrow_back_rounded, color: clay.textPrimary),
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }

    Widget? titleWidget = title;
    if (titleWidget == null && titleText != null) {
      titleWidget = Text(
        titleText!,
        style: ClayTypography.headlineMedium(color: clay.textPrimary),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: clay.surface,
        gradient: clay.surfaceGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
        border: Border(
          bottom: BorderSide(
            color: clay.borderSubtle,
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: height,
          child: NavigationToolbar(
            leading: leadingWidget != null
                ? ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: ClayGeometry.minTouchTarget,
                      minHeight: ClayGeometry.minTouchTarget,
                    ),
                    child: Center(child: leadingWidget),
                  )
                : null,
            middle: titleWidget,
            trailing: actions != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: actions!,
                  )
                : null,
            centerMiddle: true,
          ),
        ),
      ),
    );
  }
}
