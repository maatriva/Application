import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_button.dart';

enum ClayEmptyStateType {
  noData,
  noAlerts,
  offline,
  searchEmpty,
}

/// An illustrated celestial clay empty state component with gentle graphics,
/// clear reassuring messaging, and an optional call to action button.
class ClayEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? illustration;
  final ClayEmptyStateType type;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ClayEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.illustration,
    this.type = ClayEmptyStateType.noData,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    Widget visual = illustration ?? _buildDefaultIllustration(context, type, clay);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ClayGeometry.space24, vertical: ClayGeometry.space32),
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
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: ClayGeometry.space24),
              ClayButton(
                label: actionLabel!,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultIllustration(BuildContext context, ClayEmptyStateType type, ClayTheme clay) {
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
      child: Center(
        child: Icon(icon, size: 48, color: iconColor),
      ),
    );
  }
}
