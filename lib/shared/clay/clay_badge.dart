import 'package:flutter/material.dart';
import '../../core/theme/clay_theme.dart';
import '../../core/theme/clay_typography.dart';

enum ClayBadgeVariant {
  success,
  warning,
  danger,
  celestial,
  neutral,
}

/// A soft, pill-shaped clay badge (999dp radius) for telemetry metrics,
/// alerts, and device status indications with WCAG-verified contrast pairings.
class ClayBadge extends StatelessWidget {
  final String label;
  final Widget? icon;
  final ClayBadgeVariant variant;
  final EdgeInsetsGeometry padding;

  const ClayBadge({
    super.key,
    required this.label,
    this.icon,
    this.variant = ClayBadgeVariant.neutral,
    this.padding = const EdgeInsets.symmetric(
      horizontal: ClayGeometry.space12,
      vertical: ClayGeometry.space4 + 2,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    Color border;

    switch (variant) {
      case ClayBadgeVariant.success:
        bg = isDark
            ? clay.success.withValues(alpha: 0.18)
            : const Color(0xFFE8F6EE);
        fg = clay.textSuccess;
        border = clay.success.withValues(alpha: 0.35);
        break;

      case ClayBadgeVariant.warning:
        bg = isDark
            ? clay.warning.withValues(alpha: 0.18)
            : const Color(0xFFFFF7E3);
        fg = clay.textWarning;
        border = clay.warning.withValues(alpha: 0.4);
        break;

      case ClayBadgeVariant.danger:
        bg = isDark
            ? clay.danger.withValues(alpha: 0.20)
            : const Color(0xFFFFECEF);
        fg = clay.textDanger;
        border = clay.danger.withValues(alpha: 0.35);
        break;

      case ClayBadgeVariant.celestial:
        bg = isDark
            ? clay.moonGold.withValues(alpha: 0.20)
            : const Color(0xFFFFF9E5);
        fg = isDark ? clay.moonGold : const Color(0xFF8A6200);
        border = clay.moonGold.withValues(alpha: 0.45);
        break;

      case ClayBadgeVariant.neutral:
        bg = clay.surfaceAlt;
        fg = clay.textSecondary;
        border = clay.borderSubtle;
        break;
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ClayGeometry.chipRadius),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: ClayGeometry.space4 + 2),
          ],
          Text(
            label,
            style: ClayTypography.labelMedium(color: fg),
          ),
        ],
      ),
    );
  }
}
