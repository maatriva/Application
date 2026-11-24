import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maatriva/core/theme/app_colors.dart';
import 'package:maatriva/shared/models/caregiver.dart';
import 'package:maatriva/shared/widgets/bottom_navigation.dart';
import '../../provider/caregiver_access_provider.dart';
import '../widgets/countdown_flip_clock.dart';
import '../widgets/flip_clock_duration_selector.dart';

import '../../../authentication/presentation/providers/auth_provider.dart';
import '../widgets/unauthorized_caretaker_card.dart';

/// Dedicated Caretaker Management / Access Details Screen.
/// Allows parents to inspect remaining time, extend access, modify permissions, and revoke access.
class CaretakerManagementScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const CaretakerManagementScreen({super.key, required this.sessionId});

  @override
  ConsumerState<CaretakerManagementScreen> createState() =>
      _CaretakerManagementScreenState();
}

class _CaretakerManagementScreenState
    extends ConsumerState<CaretakerManagementScreen> {
  Timer? _countdownTimer;

  static const Map<String, IconData> permIcons = {
    'live_video': Icons.videocam_outlined,
    'health': Icons.monitor_heart_outlined,
    'ai_monitoring': Icons.auto_awesome_rounded,
    'ai_chatbot': Icons.smart_toy_outlined,
    'custom_parent_folder': Icons.folder_shared_outlined,
    'shop': Icons.shopping_bag_outlined,
    'real_time_alerts': Icons.notifications_active_outlined,
  };

  static const Map<String, String> permTitles = {
    'live_video': 'Live Video',
    'health': 'Health',
    'ai_monitoring': 'AI Monitoring',
    'ai_chatbot': 'AI Chatbot',
    'custom_parent_folder': 'Custom Parent Folder',
    'shop': 'Shop',
    'real_time_alerts': 'Real-Time Alerts & Notifications',
  };

  static const Map<String, String> permDescs = {
    'live_video': 'Allow caretaker to view live video',
    'health': 'Allow access to baby health data',
    'ai_monitoring': 'Allow access to AI monitoring',
    'ai_chatbot': 'Allow access to AI chatbot',
    'custom_parent_folder': 'Allow access to shared parent folder',
    'shop': 'Allow access to Shop',
    'real_time_alerts': 'Allow baby monitoring alerts',
  };

  @override
  void initState() {
    super.initState();
    // Dynamic countdown timer updating remaining time every second
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatExpiryDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year, ${hour.toString().padLeft(2, '0')}:$minute $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(caregiverAccessProvider);
    final notifier = ref.read(caregiverAccessProvider.notifier);
    final authState = ref.watch(authNotifierProvider);
    final isUnauthenticated = authState.status != AuthStatus.authenticated;

    final hasActiveCaregiver = state.activeSessions.isNotEmpty;
    final session = hasActiveCaregiver
        ? state.activeSessions.firstWhere(
            (s) => s.id == widget.sessionId,
            orElse: () => state.activeSessions.first,
          )
        : null;

    final now = DateTime.now();
    final remaining = session != null
        ? session.expiresAt.difference(now)
        : Duration.zero;
    final isExpired = session != null && remaining.isNegative;
    final isExpiringSoon =
        session != null && !isExpired && remaining.inMinutes <= 120;

    // Status colors and badges
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (isExpired) {
      statusColor = AppColors.statusCritical;
      statusLabel = 'Access Expired';
      statusIcon = Icons.cancel_rounded;
    } else if (isExpiringSoon) {
      statusColor = AppColors.statusCaution;
      statusLabel = 'Expiring Soon';
      statusIcon = Icons.warning_amber_rounded;
    } else {
      statusColor = AppColors.statusNormal;
      statusLabel = 'Access Active';
      statusIcon = Icons.check_circle_rounded;
    }

    // Dynamic permissions map
    final sessionPermissions = session?.permissions ?? state.permissions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Caretaker Access',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.navyDeep,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Manage access to your baby\'s Maatriva account',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.navyDeep,
          ),
          onPressed: () {
            if (isUnauthenticated) {
              context.go('/login');
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isUnauthenticated) ...[
                const UnauthorizedCaretakerCard(),
              ] else if (!hasActiveCaregiver || session == null) ...[
                _buildNoActiveCaregiverState(context),
              ] else ...[
                // -------------------------------------------------------------
                // 3. CARETAKER PROFILE CARD
                // -------------------------------------------------------------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.plumShadow,
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.roseClay.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Caretaker Avatar
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.4),
                            width: 2.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.blush,
                          backgroundImage: session.imageUrl.isNotEmpty
                              ? NetworkImage(session.imageUrl)
                              : null,
                          child: session.imageUrl.isEmpty
                              ? const Icon(
                                  Icons.person,
                                  color: AppColors.royalBlue,
                                  size: 30,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Profile Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyDeep,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${session.name.toLowerCase().replaceAll(' ', '')}@example.com',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Relationship: ${session.relationship}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.royalBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Status Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    statusIcon,
                                    size: 13,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    statusLabel,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // -------------------------------------------------------------
                // 5. EXPIRING SOON / EXPIRED WARNING BANNERS
                // -------------------------------------------------------------
                if (isExpired)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.blush,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.statusCritical.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cancel_rounded,
                          color: AppColors.statusCritical,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Access Expired',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.statusCritical,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'This caretaker no longer has access to your baby\'s information.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.statusCritical,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else if (isExpiringSoon)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.blush,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.statusCaution.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.statusCaution,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Access expires soon',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.statusCaution,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Your caretaker\'s access will expire in ${remaining.inHours > 0 ? '${remaining.inHours}h ' : ''}${remaining.inMinutes % 60}m.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.statusCaution,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // -------------------------------------------------------------
                // 4. REMAINING ACCESS TIME CARD (COUNTDOWN FLIP CLOCK)
                // -------------------------------------------------------------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppColors.softShadow,
                    border: Border.all(
                      color: const Color(0xFFE4F0F2),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REAL-TIME ACCESS COUNTDOWN',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Countdown Flip Clock Widget
                      CountdownFlipClock(targetExpiry: session.expiresAt),

                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Access expires:',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _formatExpiryDate(session.expiresAt),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navyDeep,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // 6. EXTEND ACCESS BUTTON
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showExtendBottomSheet(
                            context,
                            notifier,
                            session,
                          ),
                          icon: const Icon(Icons.more_time_rounded, size: 18),
                          label: Text(
                            'Extend Access',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // 7. PERMISSIONS SECTION
                // -------------------------------------------------------------
                Text(
                  'Permissions',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navyDeep,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Control what this caretaker can access',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),

                ...permTitles.keys.map((key) {
                  final val = sessionPermissions[key] ?? true;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.roseClay.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.plumShadow,
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColors.blush,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            permIcons[key] ?? Icons.settings_rounded,
                            color: AppColors.terracotta,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                permTitles[key] ?? key,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navyDeep,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                permDescs[key] ?? '',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Switch Toggle
                        Switch.adaptive(
                          value: val,
                          activeThumbColor: AppColors.royalBlue,
                          onChanged: isExpired
                              ? null
                              : (newVal) async {
                                  final updatedMap = Map<String, bool>.from(
                                    sessionPermissions,
                                  );
                                  updatedMap[key] = newVal;
                                  final success = await notifier
                                      .updateTemporaryPermissions(
                                        permissionId: session.id,
                                        permissions: updatedMap,
                                      );
                                  if (context.mounted) {
                                    if (success) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            '✓ Permissions updated',
                                          ),
                                          backgroundColor: AppColors.statusNormal,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Failed to update permission on server.',
                                          ),
                                          backgroundColor: AppColors.statusCritical,
                                        ),
                                      );
                                    }
                                  }
                                },
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 28),

                // -------------------------------------------------------------
                // 10. DANGER ZONE / REVOKE ACCESS
                // -------------------------------------------------------------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.blush,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.statusCritical.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Danger Zone',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.statusCritical,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Remove this caretaker\'s access to your baby\'s account.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.statusCritical,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showRevokeConfirmation(
                            context,
                            notifier,
                            session,
                          ),
                          icon: const Icon(
                            Icons.person_remove_rounded,
                            size: 18,
                          ),
                          label: Text(
                            'Revoke Caretaker Access',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.statusCritical,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavigation(currentIndex: -1),
    );
  }

  /// Extend Access Modal Bottom Sheet using Flip Clock
  void _showExtendBottomSheet(
    BuildContext context,
    CaregiverAccessNotifier notifier,
    ActiveSession session,
  ) {
    int selectedExtensionMinutes = 60; // Default 1 hour extension

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.predictiveCanvasBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 14),

                  FlipClockDurationSelector(
                    title: 'EXTEND ACCESS BY',
                    initialDurationLabel: '1 Hour',
                    showConfirmButton: true,
                    onTotalMinutesChanged: (totalMins) {
                      selectedExtensionMinutes = totalMins;
                    },
                    onDurationChanged: (_) {},
                    onConfirm: () async {
                      Navigator.pop(sheetContext);
                      if (selectedExtensionMinutes <= 0) return;

                      final success = await notifier.extendTemporaryAccess(
                        permissionId: session.id,
                        extensionMinutes: selectedExtensionMinutes,
                      );
                      if (mounted) {
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '✓ Extended access for ${session.name} by ${selectedExtensionMinutes ~/ 60 > 0 ? '${selectedExtensionMinutes ~/ 60}h ' : ''}${selectedExtensionMinutes % 60 > 0 ? '${selectedExtensionMinutes % 60}m' : ''}.',
                              ),
                              backgroundColor: AppColors.statusNormal,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Unable to update access duration.',
                              ),
                              backgroundColor: AppColors.statusCritical,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Revoke Access Dialog
  void _showRevokeConfirmation(
    BuildContext context,
    CaregiverAccessNotifier notifier,
    ActiveSession session,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Revoke Caretaker Access?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: AppColors.navyDeep,
          ),
        ),
        content: Text(
          '${session.name} will immediately lose access to this baby\'s information and devices.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await notifier.revokeSession(session.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Revoked access for ${session.name}.'),
                    backgroundColor: AppColors.statusCritical,
                  ),
                );
                context.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusCritical,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Revoke Access',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoActiveCaregiverState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE4F0F2), width: 1.5),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.supervisor_account_outlined,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No Active Caretaker',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.navyDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You currently have no active caregiver access granted for your baby. Tap below to generate a secure QR code invitation.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/create-caregiver-access'),
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
              label: Text(
                'Grant Caregiver Access',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
