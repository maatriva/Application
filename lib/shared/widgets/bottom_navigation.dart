import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maatriva/core/theme/app_colors.dart';
import 'package:maatriva/features/ai_monitoring/providers/ai_subscription_provider.dart';
import 'package:maatriva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:maatriva/shared/models/user_session.dart';

/// Premium Unified Bottom Navigation Bar for Maatriva.
/// Features 5 standardized items:
/// 0. Home (🏠) -> /
/// 1. Health (❤️) -> /predictive-health
/// 2. AI (✨) -> /ai-monitoring or /ai-subscription (Center Position)
/// 3. Music (🎵) -> /music
/// 4. Profile (👤) -> /profile
class BottomNavigation extends ConsumerStatefulWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const BottomNavigation({super.key, required this.currentIndex, this.onTap});

  @override
  ConsumerState<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends ConsumerState<BottomNavigation> {
  int? _tappedIndex;

  @override
  void didUpdateWidget(covariant BottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      setState(() {
        _tappedIndex = null;
      });
    }
  }

  /// Resolves the active navigation index based on current route location.
  int _getEffectiveIndex(BuildContext context) {
    if (_tappedIndex != null) return _tappedIndex!;

    try {
      final location = GoRouterState.of(context).matchedLocation;

      // Root / Home path check
      if (location == '/' || location.isEmpty) {
        return 0; // Home tab
      }

      // Health section child routes
      if (location.startsWith('/predictive-health') ||
          location.startsWith('/health-reports') ||
          location.startsWith('/telemetry-history') ||
          location.startsWith('/wellness-monitoring') ||
          location.startsWith('/profile/medical-history')) {
        return 1;
      }

      // AI Monitoring & Subscription section child routes
      if (location.startsWith('/ai')) {
        return 2;
      }

      // Music section child routes
      if (location.startsWith('/music')) {
        return 3;
      }

      // Profile & settings child routes
      if (location.startsWith('/profile') || location.startsWith('/shop')) {
        return 4;
      }
    } catch (_) {}

    return widget.currentIndex >= 0 ? widget.currentIndex : 0;
  }

  void _handleTap(BuildContext context, int index) {
    setState(() {
      _tappedIndex = index;
    });

    if (widget.onTap != null) {
      widget.onTap!(index);
      return;
    }

    final authSession = ref.read(authNotifierProvider).session;
    final isCaregiver = authSession?.role == UserRole.caregiver;
    final isRestrictedCaregiver =
        isCaregiver && !(authSession?.hasActiveCaregiverPermission ?? false);

    if (isRestrictedCaregiver && index != 0 && index != 4) {
      context.go('/');
      return;
    }

    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/predictive-health');
        break;
      case 2:
        if (isCaregiver) {
          context.go('/ai-monitoring');
        } else {
          final subState = ref.read(aiSubscriptionProvider);
          if (subState.isSubscribed) {
            context.go('/ai-monitoring');
          } else {
            context.go('/ai-subscription');
          }
        }
        break;
      case 3:
        context.go('/music');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = _getEffectiveIndex(context);
    final authSession = ref.watch(authNotifierProvider).session;
    final isRestrictedCaregiver =
        authSession?.role == UserRole.caregiver &&
        !(authSession?.hasActiveCaregiverPermission ?? false);
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 360;

    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.only(
          left: isNarrow ? 8 : 14,
          right: isNarrow ? 8 : 14,
          bottom: 10,
        ),
        height: 64,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.warmWhite.withValues(alpha: 0.98),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3A2F4B).withValues(alpha: 0.08),
                blurRadius: 16,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: AppColors.blush.withValues(alpha: 0.9),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                activeIndex,
                0,
                Icons.cottage_rounded,
                'Home',
              ),
              if (!isRestrictedCaregiver) ...[
                _buildNavItem(
                  context,
                  activeIndex,
                  1,
                  Icons.monitor_heart_rounded,
                  'Health',
                ),
                _buildNavItem(
                  context,
                  activeIndex,
                  2,
                  Icons.auto_awesome_rounded,
                  'AI',
                ),
                _buildNavItem(
                  context,
                  activeIndex,
                  3,
                  Icons.music_note_rounded,
                  'Music',
                ),
              ],
              _buildNavItem(
                context,
                activeIndex,
                4,
                Icons.person_rounded,
                'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int activeIndex,
    int index,
    IconData icon,
    String label,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = activeIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _handleTap(context, index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: isSelected ? 42 : 34,
              height: isSelected ? 34 : 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: isSelected
                    ? (isDark
                        ? AppColors.terracottaDark
                        : AppColors.terracotta)
                    : Colors.transparent,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.terracotta.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? AppColors.cream.withValues(alpha: 0.6)
                          : AppColors.deepPlum.withValues(alpha: 0.6)),
                  size: isSelected ? 20 : 19,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? (isDark
                        ? AppColors.terracottaSoft
                        : AppColors.terracotta)
                    : (isDark
                        ? AppColors.cream.withValues(alpha: 0.7)
                        : AppColors.deepPlum.withValues(alpha: 0.7)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
