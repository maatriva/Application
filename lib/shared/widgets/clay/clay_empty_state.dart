import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_button.dart';

enum ClayEmptyStateType { noData, noAlerts, offline, searchEmpty }

/// An illustrated celestial clay empty state component with gentle graphics,
/// clear reassuring messaging, and an optional call to action button.
class ClayEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? illustration;
  final dynamic icon;
  final ClayEmptyStateType type;
  final String? actionLabel;
  final String? buttonText;
  final VoidCallback? onAction;
  final VoidCallback? onButtonPressed;

  const ClayEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.illustration,
    this.icon,
    this.type = ClayEmptyStateType.noData,
    this.actionLabel,
    this.buttonText,
    this.onAction,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    Widget visual;
    if (illustration != null) {
      visual = illustration!;
    } else if (icon is IconData) {
      visual = Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: clay.secondary.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon as IconData, size: 40, color: clay.secondary),
      );
    } else if (icon is Widget) {
      visual = icon as Widget;
    } else {
      visual = _buildDefaultIllustration(context, type, clay);
    }

    final effectiveActionLabel = actionLabel ?? buttonText;
    final effectiveOnAction = onAction ?? onButtonPressed;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ClayGeometry.space24,
          vertical: ClayGeometry.space32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            visual,
            const SizedBox(height: ClayGeometry.space24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: ClayTypography.headlineMedium(color: clay.textPrimary),
            ),
            const SizedBox(height: ClayGeometry.space8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: ClayTypography.bodyMedium(color: clay.textSecondary),
              ),
            ),
            if (effectiveActionLabel != null && effectiveOnAction != null) ...[
              const SizedBox(height: ClayGeometry.space24),
              ClayButton(
                label: effectiveActionLabel,
                onPressed: effectiveOnAction,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultIllustration(
    BuildContext context,
    ClayEmptyStateType type,
    ClayTheme clay,
  ) {
    IconData icon;
    Color iconColor;

    switch (type) {
      case ClayEmptyStateType.noAlerts:
        icon = Icons.nightlight_round;
        iconColor = clay.moonGold;
        break;
      case ClayEmptyStateType.offline:
        icon = Icons.wifi_off_rounded;
        iconColor = clay.warning;
        break;
      case ClayEmptyStateType.searchEmpty:
        icon = Icons.search_off_rounded;
        iconColor = clay.secondary;
        break;
      case ClayEmptyStateType.noData:
        icon = Icons.cloud_outlined;
        iconColor = clay.primary;
        break;
    }

    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: clay.surfaceAlt,
        shape: BoxShape.circle,
        border: Border.all(color: clay.borderSubtle, width: 2),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(child: Icon(icon, size: 48, color: iconColor)),
    );
  }
}
