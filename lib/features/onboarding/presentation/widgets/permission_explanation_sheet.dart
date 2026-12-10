import 'package:flutter/material.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';

class PermissionExplanationSheet extends StatelessWidget {
  final VoidCallback onGrant;
  final VoidCallback? onDismiss;

  const PermissionExplanationSheet({
    super.key,
    required this.onGrant,
    this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onGrant,
    VoidCallback? onDismiss,
  }) {
    return ClaySheet.show(
      context: context,
      title: context.l10n.permissionTitle,
      builder: (sheetContext) => PermissionExplanationSheet(
        onGrant: () {
          Navigator.of(sheetContext).pop();
          onGrant();
        },
        onDismiss: () {
          Navigator.of(sheetContext).pop();
          onDismiss?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildItem(
            context,
            icon: Icons.notifications_active_rounded,
            color: clay.primary,
            title: 'Gentle Cry & Motion Alerts',
            description: l10n.permissionNotificationDesc,
          ),
          const SizedBox(height: 16),
          _buildItem(
            context,
            icon: Icons.videocam_rounded,
            color: clay.secondary,
            title: 'Live Nursery Video Stream',
            description: l10n.permissionCameraDesc,
          ),
          const SizedBox(height: 16),
          _buildItem(
            context,
            icon: Icons.bluetooth_searching_rounded,
            color: clay.success,
            title: 'Smart Cradle Bluetooth Pairing',
            description: l10n.permissionBluetoothDesc,
          ),
          const SizedBox(height: 28),
          ClayButton(
            text: l10n.grantPermissions,
            icon: Icons.check_circle_rounded,
            variant: ClayButtonVariant.primary,
            onPressed: onGrant,
          ),
          const SizedBox(height: 12),
          ClayButton(
            text: l10n.maybeLater,
            variant: ClayButtonVariant.ghost,
            onPressed: () {
              if (onDismiss != null) {
                onDismiss!();
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    final clay = ClayTheme.of(context);

    return ClayCard(
      elevation: 3,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClayIconBubble(icon: icon, color: color, size: 44, iconSize: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: clay.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: clay.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
