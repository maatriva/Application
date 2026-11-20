import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/models/user_session.dart';
import '../../../../shared/models/vitals_telemetry.dart';
import '../../../../shared/widgets/clay/clay.dart';
import '../../../alerts/domain/alert_severity.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../onboarding/providers/onboarding_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/baby_status_hero_card.dart';
import '../widgets/soothe_baby_sheet.dart';
import 'night_watch_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const HomeScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late int _selectedTab;
  bool _dismissedSunsetBanner = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onboardingState = ref.read(onboardingProvider);
      if (!onboardingState.isCompleted) {
        context.go('/onboarding');
      }
    });
  }

  String _getBabyStatus(Map<String, VitalsTelemetry>? telemetry) {
    if (telemetry == null) return 'Awake';
    final cryVal = telemetry['cry_detection']?.value ?? 0.0;
    if (cryVal > 0) return 'Crying';
    final sleepVal = telemetry['sleep_stage']?.value ?? 0.0;
    if (sleepVal > 0) return 'Sleeping';
    return 'Awake';
  }

  String _getCalmStatusSummary(
    BuildContext context,
    String babyName,
    String status,
    bool isCradleOffline,
  ) {
    final l10n = context.l10n;
    final name = babyName.isNotEmpty ? babyName : 'Baby';

    if (isCradleOffline) {
      return l10n.homeStatusOffline;
    }

    switch (status.toLowerCase()) {
      case 'sleeping':
        return l10n.homeStatusSleeping(name);
      case 'crying':
      case 'fussing':
        return l10n.homeStatusFussing(name);
      default:
        return l10n.homeStatusAwake(name);
    }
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

  void _onBottomNavTap(int index) {
    setState(() => _selectedTab = index);
    switch (index) {
      case 0:
        // Already on Home
        break;
      case 1:
        context.go('/predictive-health');
        break;
      case 2:
        context.go('/music');
        break;
      case 3:
        context.push('/notifications');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;
    final authState = ref.watch(authNotifierProvider);
    final baby = ref.watch(dashboardProvider.select((s) => s.baby));
    final device = ref.watch(dashboardProvider.select((s) => s.device));
    final profile = ref.watch(profileProvider);
    final telemetry = ref.watch(
      dashboardProvider.select((s) => s.latestTelemetry),
    );
    final isLoading = ref.watch(dashboardProvider.select((s) => s.isLoading));
    final isCaregiver = authState.session?.role == UserRole.caregiver;

    final isCradleOffline =
        device == null ||
        (device.status != 'online' &&
            device.status != 'ONLINE' &&
            device.status != 'Connected' &&
            device.status != 'PAIRED');

    final babyName = baby?.name ?? profile.babyName;
    final status = _getBabyStatus(telemetry);
    final calmSummary = _getCalmStatusSummary(
      context,
      babyName,
      status,
      isCradleOffline,
    );

    return Scaffold(
      appBar: ClayAppBar(
        title: l10n.appName,
        leading: ClayIconBubble(
          icon: Icons.nightlight_round,
          color: clay.moonGold,
          size: 40,
          iconSize: 20,
          onTap: () {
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
        ),
        actions: [
          ClayIconBubble(
            icon: Icons.notifications_none_rounded,
            color: clay.secondary,
            size: 40,
            iconSize: 20,
            tooltip: 'Alerts',
            onTap: () => context.push('/notifications'),
          ),
          const SizedBox(width: 8),
          ClayIconBubble(
            icon: Icons.person_outline_rounded,
            color: clay.primary,
            size: 40,
            iconSize: 20,
            tooltip: 'Profile',
            onTap: () => context.go('/profile'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CelestialBackground(),
          if (isLoading)
            _buildLoadingSkeleton(clay)
          else if (baby == null && isCaregiver)
            _buildCaregiverEmptyState(context, clay)
          else
            ShootingStarRefreshIndicator(
              onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sunset suggestion banner if evening & not dismissed
                    if (NightWatchScreen.isSunsetTime() &&
                        !_dismissedSunsetBanner)
                      _buildSunsetBanner(
                        context,
                        clay,
                        babyName,
                        status,
                        telemetry,
                      ),

                    // Top Calm Summary Headline
                    Text(
                      calmSummary,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: clay.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.homeCalmGreeting,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        color: clay.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Offline cradle warning banner if disconnected
                    if (isCradleOffline)
                      _buildOfflineBanner(context, clay, l10n),

                    // Baby Moon Hero Card with 3D Tilt and Status Glow
                    BabyStatusHeroCard(
                      babyName: babyName,
                      statusText: status,
                      isCradleOffline: isCradleOffline,
                      comfortScore: (telemetry?['comfort_score']?.value ?? 92.0)
                          .toInt(),
                      onTap: () => context.go('/predictive-health'),
                    ),
                    const SizedBox(height: 22),

                    // Primary Thumb Reach Quick Actions
                    _buildPrimaryActions(
                      context,
                      clay,
                      l10n,
                      babyName,
                      profile.pediatricianPhone,
                    ),
                    const SizedBox(height: 24),

                    // Metric Tiles Section with ClayProgressRing
                    _buildMetricTiles(context, clay, l10n, telemetry),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: ClayBottomNav(
        currentIndex: _selectedTab,
        onTap: _onBottomNavTap,
        items: const [
          ClayNavItem(icon: Icons.cottage_rounded, label: 'Home'),
          ClayNavItem(icon: Icons.monitor_heart_rounded, label: 'Health'),
          ClayNavItem(icon: Icons.music_note_rounded, label: 'Lullabies'),
          ClayNavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
          ClayNavItem(icon: Icons.person_rounded, label: 'Profile'),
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
      padding: const EdgeInsets.only(bottom: 16),
      child: ClayCard(
        elevation: 3,
        surfaceColor: clay.secondary.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            ClayIconBubble(
              icon: Icons.nights_stay_rounded,
              color: clay.secondary,
              size: 40,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sunset in Nursery',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: clay.textPrimary,
                    ),
                  ),
                  Text(
                    'Switch to OLED Night Watch mode?',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: clay.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            ClayButton(
              text: 'Turn On',
              variant: ClayButtonVariant.secondary,
              height: 38,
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
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: clay.textSecondary,
              ),
              onPressed: () => setState(() => _dismissedSunsetBanner = true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner(
    BuildContext context,
    ClayTheme clay,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClayCard(
        elevation: 3,
        surfaceColor: clay.danger.withValues(alpha: 0.12),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClayIconBubble(
              icon: Icons.cloud_off_rounded,
              color: clay.danger,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: clay.danger,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          AlertSeverityLevel.urgent.label,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.cradleOfflineTitle,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: clay.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.cradleOfflineInstructions,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12.5,
                      color: clay.textSecondary,
                      height: 1.35,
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

  Widget _buildPrimaryActions(
    BuildContext context,
    ClayTheme clay,
    AppLocalizations l10n,
    String babyName,
    String? pediatricianPhone,
  ) {
    return Row(
      children: [
        // 1. View Camera
        Expanded(
          child: ClayButton(
            text: l10n.actionViewCamera,
            icon: Icons.videocam_rounded,
            variant: ClayButtonVariant.primary,
            height: 52,
            onPressed: () => context.go('/wellness-monitoring'),
          ),
        ),
        const SizedBox(width: 10),

        // 2. Soothe Baby
        Expanded(
          child: ClayButton(
            text: l10n.actionSoothe,
            icon: Icons.waves_rounded,
            variant: ClayButtonVariant.secondary,
            height: 52,
            onPressed: () => SootheBabySheet.show(context, babyName: babyName),
          ),
        ),
        const SizedBox(width: 10),

        // 3. Call Paediatrician
        ClayIconBubble(
          icon: Icons.phone_in_talk_rounded,
          color: clay.danger,
          size: 52,
          iconSize: 24,
          tooltip: l10n.actionCallDoctor,
          onTap: () => _callPediatrician(pediatricianPhone),
        ),
      ],
    );
  }

  Widget _buildMetricTiles(
    BuildContext context,
    ClayTheme clay,
    AppLocalizations l10n,
    Map<String, VitalsTelemetry>? telemetry,
  ) {
    final hr = telemetry?['heart_rate']?.value.toInt() ?? 118;
    final temp = telemetry?['room_temp']?.value ?? 24.2;
    final humidity = telemetry?['humidity']?.value.toInt() ?? 55;
    final comfort = telemetry?['comfort_score']?.value ?? 94.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nursery Wellness',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: clay.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Comfort Score Ring Tile
            Expanded(
              child: ClayCard(
                elevation: 3,
                onTap: () => context.go('/predictive-health'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ClayProgressRing(
                      progress: (comfort / 100.0).clamp(0.0, 1.0),
                      size: 68,
                      strokeWidth: 7,
                      color: clay.success,
                      child: Text(
                        '${comfort.toInt()}%',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: clay.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.metricComfortScore,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: clay.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Heart Rate Tile (Tap for raw measurements)
            Expanded(
              child: ClayCard(
                elevation: 3,
                onTap: () => context.go('/telemetry-history?type=heart_rate'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ClayIconBubble(
                      icon: Icons.favorite_rounded,
                      color: clay.danger,
                      size: 50,
                      iconSize: 26,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$hr bpm',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: clay.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.metricHeartRate,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: clay.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Room Temperature
            Expanded(
              child: ClayCard(
                elevation: 3,
                onTap: () => context.go('/telemetry-history?type=room_temp'),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClayIconBubble(
                      icon: Icons.thermostat_rounded,
                      color: clay.warning,
                      size: 42,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${temp.toStringAsFixed(1)}°C',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: clay.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.metricRoomTemp,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: clay.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Nursery Humidity
            Expanded(
              child: ClayCard(
                elevation: 3,
                onTap: () => context.go('/wellness-monitoring'),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClayIconBubble(
                      icon: Icons.water_drop_rounded,
                      color: clay.secondary,
                      size: 42,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$humidity%',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: clay.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.metricHumidity,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: clay.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCaregiverEmptyState(BuildContext context, ClayTheme clay) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClayEmptyState(
          title: 'Join Shared Baby',
          message:
              'No active baby monitoring session assigned. Scan the QR code generated on the parent\'s device to monitor.',
          icon: Icons.qr_code_scanner_rounded,
          buttonText: 'Scan QR Code',
          onButtonPressed: () => context.push('/join-shared-baby'),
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
          ClaySkeleton.card(height: 180),
          SizedBox(height: 20),
          ClaySkeleton.line(height: 48),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: ClaySkeleton.card(height: 120)),
              SizedBox(width: 12),
              Expanded(child: ClaySkeleton.card(height: 120)),
            ],
          ),
        ],
      ),
    );
  }
}
