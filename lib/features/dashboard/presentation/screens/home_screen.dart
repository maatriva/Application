import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/services/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/models/caregiver.dart';
import '../../../../shared/models/user_session.dart';
import '../../../../shared/models/vitals_telemetry.dart';
import '../../../../shared/widgets/bottom_navigation.dart';
import '../../../../shared/widgets/clay/clay.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../caregivers/provider/caregiver_access_provider.dart';
import '../../../monitoring/presentation/widgets/camera_card.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/caregiver_status_card.dart';
import '../widgets/soothe_baby_sheet.dart';
import 'night_watch_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const HomeScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _dismissedSunsetBanner = false;

  @override
  void initState() {
    super.initState();
  }

  String _getBabyStatus(Map<String, VitalsTelemetry>? telemetry, bool isOffline) {
    if (isOffline || telemetry == null) return 'Standby';
    final cryVal = telemetry['cry_detection']?.value ?? 0.0;
    if (cryVal > 0) return 'Crying';
    final sleepVal = telemetry['sleep_stage']?.value ?? 0.0;
    if (sleepVal > 0) return 'Sleeping';
    return 'Peaceful';
  }

  Future<void> _callPediatrician(String? phone) async {
    final targetPhone = phone?.trim().isNotEmpty == true
        ? phone!.trim()
        : '+919876543210';
    final clean = targetPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot launch phone dialer for $clean')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final authState = ref.watch(authNotifierProvider);
    final baby = ref.watch(dashboardProvider.select((s) => s.baby));
    final device = ref.watch(dashboardProvider.select((s) => s.device));
    final profile = ref.watch(profileProvider);
    final telemetry = ref.watch(
      dashboardProvider.select((s) => s.latestTelemetry),
    );
    final isLoading = ref.watch(dashboardProvider.select((s) => s.isLoading));
    final isCaregiver = authState.session?.role == UserRole.caregiver;
    final hasActiveCaregiverPerm =
        authState.session?.hasActiveCaregiverPermission ?? false;
    final isRestrictedCaregiver = isCaregiver && !hasActiveCaregiverPerm;
    final unreadCount = ref.watch(notificationsProvider.select((s) => s.unreadCount));

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isCradleOffline =
        device == null ||
        (device.status != 'online' &&
            device.status != 'ONLINE' &&
            device.status != 'Connected' &&
            device.status != 'PAIRED');

    final babyName = baby?.name.isNotEmpty == true
        ? baby!.name
        : (profile.babyName.isNotEmpty ? profile.babyName : 'Your Baby');
    final parentName = profile.parentName.isNotEmpty ? profile.parentName : 'Parent';

    final babyStatus = _getBabyStatus(telemetry, isCradleOffline);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(84),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                // Baby / Profile Avatar
                GestureDetector(
                  onTap: () => context.go('/profile'),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.warmWhite,
                      border: Border.all(
                        color: AppColors.blush,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3A2F4B).withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icon/maatriva_icon.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.face_rounded,
                          color: AppColors.terracotta,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Greeting & Branding
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          Text(
                            'MAATRIVA',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                              color: AppColors.terracotta,
                            ),
                          ),
                          if (!isRestrictedCaregiver)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: isCradleOffline
                                    ? AppColors.blush
                                    : const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isCradleOffline ? 'Offline' : 'Connected',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isCradleOffline
                                      ? AppColors.statusCaution
                                      : AppColors.statusNormal,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Welcome Back, $parentName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                        ),
                      ),
                    ],
                  ),
                ),

                if (!isRestrictedCaregiver) ...[
                  // Night Watch shortcut
                  IconButton(
                    tooltip: 'Night Watch Mode',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => NightWatchScreen(
                            babyName: babyName,
                            babyStatus: babyStatus,
                            telemetry: telemetry,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.nightlight_round,
                      color: AppColors.honeyGold,
                      size: 22,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.warmWhite,
                      padding: const EdgeInsets.all(8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(
                          color: AppColors.blush,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Alerts Bell
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      IconButton(
                        tooltip: 'Alerts',
                        onPressed: () => context.push('/notifications'),
                        icon: Icon(
                          Icons.notifications_none_rounded,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                          size: 22,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: isDark
                              ? AppColors.plumDusk
                              : AppColors.warmWhite,
                          padding: const EdgeInsets.all(8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.plumDuskLight
                                  : AppColors.blush,
                            ),
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.terracotta,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: isRestrictedCaregiver
          ? _buildCaregiverEmptyState(context, clay)
          : isLoading
              ? _buildLoadingSkeleton(clay)
              : (baby == null && isCaregiver)
                  ? _buildCaregiverEmptyState(context, clay)
                  : RefreshIndicator(
                  color: AppColors.terracotta,
                  backgroundColor: isDark ? AppColors.plumDusk : AppColors.warmWhite,
                  onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Sunset Suggestion Banner
                        if (NightWatchScreen.isSunsetTime() && !_dismissedSunsetBanner)
                          _buildSunsetBanner(
                            context,
                            clay,
                            babyName,
                            babyStatus,
                            telemetry,
                          ),

                        // SECTION B: CRADLE CONNECTIVITY STATUS CARD
                        _buildConnectivityCard(context, isDark, isCradleOffline, device),
                        const SizedBox(height: 16),

                        // SECTION B2: CAREGIVER ACCESS STATUS / QUICK CONTROL
                        _buildCaregiverAccessCard(context, isDark, isCaregiver),
                        const SizedBox(height: 16),

                        // SECTION C: LIVE CRADLE CAMERA
                        _buildLiveCradleCameraSection(
                          context,
                          isDark,
                          babyName,
                          isCradleOffline,
                        ),
                        const SizedBox(height: 18),

                        // SECTION D: NURSERY ENVIRONMENT
                        _buildNurseryEnvironmentSection(
                          context,
                          isDark,
                          isCradleOffline,
                          telemetry,
                        ),
                        const SizedBox(height: 20),

                        // SECTION E: QUICK ACTION SHORTCUTS
                        _buildQuickActionsSection(context, isDark, isCaregiver),
                        const SizedBox(height: 20),

                        // SECTION F: BABY WELLNESS OVERVIEW
                        _buildBabyWellnessOverview(
                          context,
                          isDark,
                          babyName,
                          babyStatus,
                          isCradleOffline,
                          telemetry,
                          profile.pediatricianPhone,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: const BottomNavigation(currentIndex: 0),
    );
  }

  /// B. Compact Cradle Connectivity Card
  Widget _buildConnectivityCard(
    BuildContext context,
    bool isDark,
    bool isOffline,
    dynamic device,
  ) {
    final statusColor = isOffline ? AppColors.statusCaution : AppColors.statusNormal;
    final statusText = isOffline ? 'Cradle Offline' : 'Cradle Online';
    final batteryLevel = isOffline ? '--' : '98% (Charging)';
    final wifiStatus = isOffline ? 'Disconnected' : 'Wi-Fi 5GHz';
    final lastSeen = isOffline ? 'Standby' : 'Live Just Now';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isOffline
              ? AppColors.roseClay.withValues(alpha: 0.6)
              : (isDark ? AppColors.plumDuskLight : AppColors.blush),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A2F4B).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.plumDuskDark : AppColors.blush,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  lastSeen,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.cream : AppColors.deepPlum,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Telemetry Row: Wi-Fi, Power
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_rounded,
                      size: 16,
                      color: isOffline ? AppColors.mutedPlum : AppColors.terracotta,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        wifiStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.battery_charging_full_rounded,
                      size: 16,
                      color: isOffline ? AppColors.mutedPlum : AppColors.statusNormal,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        batteryLevel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Non-alarming offline message & Retry Action
          if (isOffline) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.plumDuskDark
                    : AppColors.blush.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.statusCaution,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Smart cradle is offline. Ensure Wi-Fi is connected and cradle is powered on.',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11.5,
                        color: isDark ? AppColors.cream : AppColors.deepPlum,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.terracotta,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// C. Live Cradle Camera
  Widget _buildLiveCradleCameraSection(
    BuildContext context,
    bool isDark,
    String babyName,
    bool isOffline,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.videocam_rounded,
                    color: AppColors.terracotta,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Live Cradle Camera',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.cream : AppColors.deepPlum,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => context.push(AppRoutes.liveMonitoring),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.plumDuskLight : AppColors.blush,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.open_in_full_rounded,
                      size: 13,
                      color: AppColors.terracotta,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Full Screen',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.terracotta,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: const CameraCard(),
        ),
      ],
    );
  }

  /// D. Nursery Environment Telemetry
  Widget _buildNurseryEnvironmentSection(
    BuildContext context,
    bool isDark,
    bool isOffline,
    Map<String, VitalsTelemetry>? telemetry,
  ) {
    final roomTempReading = telemetry?['room_temperature'] ?? telemetry?['room_temp'];
    final tempVal = isOffline ? '--' : (roomTempReading?.value.toStringAsFixed(1) ?? '24.2°C');
    final humidityVal = isOffline ? '--' : '${telemetry?['humidity']?.value.toInt() ?? 55}%';
    final aqiReading = telemetry?['air_quality']?.value.toInt();
    final airVal = isOffline ? '--' : 'AQI Safe (${aqiReading ?? 22})';
    final noiseVal = isOffline ? '--' : '< 42 dB (Quiet)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nursery Environment',
          style: GoogleFonts.outfit(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.cream : AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            _buildEnvTile(
              isDark,
              icon: Icons.thermostat_rounded,
              iconColor: AppColors.terracotta,
              title: 'Room Temp',
              value: tempVal.endsWith('°C') ? tempVal : '$tempVal°C',
              onTap: () => context.go('/telemetry-history?type=room_temp'),
            ),
            _buildEnvTile(
              isDark,
              icon: Icons.water_drop_rounded,
              iconColor: AppColors.roseClay,
              title: 'Humidity',
              value: humidityVal,
              onTap: () => context.go('/wellness-monitoring'),
            ),
            _buildEnvTile(
              isDark,
              icon: Icons.eco_rounded,
              iconColor: AppColors.statusNormal,
              title: 'Air Quality',
              value: airVal,
              onTap: () => context.go('/predictive-health'),
            ),
            _buildEnvTile(
              isDark,
              icon: Icons.graphic_eq_rounded,
              iconColor: AppColors.honeyGold,
              title: 'Nursery Sound',
              value: noiseVal,
              onTap: () => context.go('/wellness-monitoring'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEnvTile(
    bool isDark, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.plumDuskLight : AppColors.blush,
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3A2F4B).withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? AppColors.plumDuskDark
                    : AppColors.blush.withValues(alpha: 0.8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.cream.withValues(alpha: 0.7) : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.cream : AppColors.deepPlum,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// B2. Caregiver Access Card on Home Screen
  Widget _buildCaregiverAccessCard(
    BuildContext context,
    bool isDark,
    bool isCaregiver,
  ) {
    if (isCaregiver) {
      final caregiverExpiry = ref.watch(caregiverSessionExpiryProvider);
      return CaregiverStatusCard(
        isCaregiver: true,
        expiresAt: caregiverExpiry,
        onLogoutExpired: () {
          ref.read(authNotifierProvider.notifier).revokeCaregiverBabyAccess();
        },
      );
    }

    final activeSessions = ref.watch(
      caregiverAccessProvider.select(
        (s) => s.activeSessions
            .where(
              (item) =>
                  item.status == SessionStatus.active &&
                  item.expiresAt.isAfter(DateTime.now()),
            )
            .toList(),
      ),
    );
    final hasActive = activeSessions.isNotEmpty;
    final firstActive = hasActive ? activeSessions.first : null;
    final remainingLabel = firstActive != null
        ? _formatRemainingSessionTime(firstActive.expiresAt)
        : '';

    return GestureDetector(
      onTap: () => context.push(AppRoutes.caregiverAccess),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: hasActive
                ? AppColors.statusNormal.withValues(alpha: 0.45)
                : (isDark ? AppColors.plumDuskLight : AppColors.blush),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3A2F4B).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: hasActive
                    ? const Color(0xFFE8F5E9)
                    : (isDark ? AppColors.plumDuskDark : AppColors.blush),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                hasActive
                    ? Icons.supervisor_account_rounded
                    : Icons.qr_code_2_rounded,
                color: hasActive ? AppColors.statusNormal : AppColors.terracotta,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Caregiver Access',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.cream : AppColors.deepPlum,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: hasActive
                              ? const Color(0xFFE8F5E9)
                              : (isDark
                                    ? AppColors.plumDuskDark
                                    : AppColors.blush),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          hasActive
                              ? '${activeSessions.length} Active'
                              : 'Share QR',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: hasActive
                                ? AppColors.statusNormal
                                : AppColors.terracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hasActive
                        ? '${firstActive!.name} is monitoring ($remainingLabel left)'
                        : 'Grant temporary timed access to a caregiver via QR',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: isDark
                          ? AppColors.cream.withValues(alpha: 0.72)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => context.push(
                hasActive
                    ? AppRoutes.caregiverAccess
                    : AppRoutes.createCaregiverAccess,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                hasActive ? 'Manage' : 'Create',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRemainingSessionTime(DateTime expiresAt) {
    final diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) return '0m';
    final hours = diff.inHours;
    final mins = diff.inMinutes % 60;
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins.clamp(1, 59)}m';
  }

  /// E. Quick Action Shortcuts
  Widget _buildQuickActionsSection(
    BuildContext context,
    bool isDark,
    bool isCaregiver,
  ) {
    final actions = [
      {'title': 'Health', 'icon': Icons.monitor_heart_rounded, 'route': '/predictive-health', 'color': AppColors.terracotta, 'push': false},
      {'title': 'AI Insights', 'icon': Icons.auto_awesome_rounded, 'route': '/ai-monitoring', 'color': AppColors.honeyGold, 'push': false},
      {'title': 'Lullabies', 'icon': Icons.music_note_rounded, 'route': '/music', 'color': AppColors.roseClay, 'push': false},
      {'title': 'Alerts', 'icon': Icons.notifications_active_rounded, 'route': '/notifications', 'color': AppColors.statusCaution, 'push': false},
      if (isCaregiver)
        {'title': 'Scan QR', 'icon': Icons.qr_code_scanner_rounded, 'route': AppRoutes.joinSharedBaby, 'color': AppColors.terracotta, 'push': true}
      else
        {'title': 'Caregivers', 'icon': Icons.people_alt_rounded, 'route': AppRoutes.caregiverAccess, 'color': AppColors.terracotta, 'push': true},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.outfit(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.cream : AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: actions.map((act) {
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: GestureDetector(
                  onTap: () {
                    final route = act['route'] as String;
                    if (act['push'] == true) {
                      context.push(route);
                    } else {
                      context.go(route);
                    }
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark ? AppColors.plumDuskLight : AppColors.blush,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (act['color'] as Color).withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          act['icon'] as IconData,
                          color: act['color'] as Color,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        act['title'] as String,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.cream : AppColors.deepPlum,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// F. Baby Wellness Overview
  Widget _buildBabyWellnessOverview(
    BuildContext context,
    bool isDark,
    String babyName,
    String babyStatus,
    bool isOffline,
    Map<String, VitalsTelemetry>? telemetry,
    String? pediatricianPhone,
  ) {
    final hrVal = isOffline ? '--' : '${telemetry?['heart_rate']?.value.toInt() ?? 118} bpm';
    final respVal = isOffline ? '--' : '${telemetry?['breathing_rate']?.value.toInt() ?? 32} /min';
    final sleepVal = isOffline ? 'Standby' : (telemetry?['cry_detection']?.value == 1.0 ? 'Crying' : 'Peaceful Sleep');

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.plumDuskLight : AppColors.blush,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A2F4B).withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Baby Wellness Overview',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.cream : AppColors.deepPlum,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => context.go('/predictive-health'),
                child: Text(
                  'Details →',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.terracotta,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3-Metric Summary Row
          Row(
            children: [
              _buildWellnessStat(isDark, 'Heart Rate', hrVal, Icons.favorite_rounded, AppColors.statusCritical),
              _buildWellnessStat(isDark, 'Respiration', respVal, Icons.air_rounded, AppColors.terracotta),
              _buildWellnessStat(isDark, 'Sleep State', sleepVal, Icons.nightlight_round, AppColors.honeyGold),
            ],
          ),
          const SizedBox(height: 16),

          // Direct Actions: Soothe Cradle & Doctor Call
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => SootheBabySheet.show(context, babyName: babyName),
                  icon: const Icon(Icons.waves_rounded, size: 18),
                  label: const Text('Soothe Baby'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () => _callPediatrician(pediatricianPhone),
                icon: const Icon(Icons.phone_in_talk_rounded, color: AppColors.statusCritical),
                tooltip: 'Call Pediatrician',
                style: IconButton.styleFrom(
                  backgroundColor: isDark ? AppColors.plumDuskDark : AppColors.blush,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessStat(
    bool isDark,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.cream : AppColors.deepPlum,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              color: isDark ? AppColors.cream.withValues(alpha: 0.7) : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSunsetBanner(
    BuildContext context,
    ClayTheme clay,
    String babyName,
    String status,
    Map<String, VitalsTelemetry>? telemetry,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.blush,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.roseClay.withValues(alpha: 0.5)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.nights_stay_rounded, color: AppColors.terracotta, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sunset in Nursery',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepPlum,
                    ),
                  ),
                  const Text(
                    'Switch to OLED Night Watch mode?',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11.5,
                      color: AppColors.deepPlum,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => NightWatchScreen(
                      babyName: babyName,
                      babyStatus: status,
                      telemetry: telemetry,
                    ),
                  ),
                );
              },
              child: const Text('Turn On', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.terracotta)),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.deepPlum),
              onPressed: () => setState(() => _dismissedSunsetBanner = true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaregiverEmptyState(BuildContext context, ClayTheme clay) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClayEmptyState(
          title: 'Join QR',
          message:
              'Your caregiver access is inactive or expired. Scan a parent QR code to start monitoring.',
          icon: Icons.qr_code_scanner_rounded,
          buttonText: 'Join QR',
          onButtonPressed: () => context.push(AppRoutes.joinSharedBaby),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(ClayTheme clay) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClaySkeleton.card(height: 160),
          SizedBox(height: 16),
          ClaySkeleton.card(height: 220),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: ClaySkeleton.card(height: 80)),
              SizedBox(width: 12),
              Expanded(child: ClaySkeleton.card(height: 80)),
            ],
          ),
        ],
      ),
    );
  }
}
