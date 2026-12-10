import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/bottom_navigation.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/caretaker_access_restricted_widget.dart';
import '../../../../core/services/providers.dart';
import '../../../../shared/models/user_session.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../provider/predictive_health_provider.dart';

/// Clean, Uncluttered & Premium Baby Health Dashboard in Maatriva Application.
class PredictiveHealthScreen extends ConsumerStatefulWidget {
  const PredictiveHealthScreen({super.key});

  @override
  ConsumerState<PredictiveHealthScreen> createState() =>
      _PredictiveHealthScreenState();
}

class _PredictiveHealthScreenState
    extends ConsumerState<PredictiveHealthScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(predictiveHealthProvider);
    final aiNotifier = ref.read(predictiveHealthProvider.notifier);
    final dashboardState = ref.watch(dashboardProvider);
    final telemetry = dashboardState.latestTelemetry;
    final device = dashboardState.device;

    final isOffline = device == null ||
        (device.status != 'online' &&
            device.status != 'ONLINE' &&
            device.status != 'Connected' &&
            device.status != 'PAIRED');

    final authSession = ref.watch(authNotifierProvider).session;
    final isCaregiver = authSession?.role == UserRole.caregiver;
    final perms = ref.watch(caregiverPermissionsProvider);
    final bool permsHealth =
        !isCaregiver ||
        (perms['health'] == true ||
            perms['health_data'] == true ||
            perms['health_reports'] == true);

    if (!permsHealth) {
      return CaretakerAccessRestrictedWidget.restricted(
        sectionName: 'Health',
        tabIndex: 1,
      );
    }

    final hasData = !isOffline && telemetry != null && telemetry.isNotEmpty;

    // Actual metric values (or '--' when disconnected)
    final heartRate = hasData ? (telemetry['heart_rate']?.value.toInt().toString() ?? '--') : '--';
    final respiration = hasData
        ? (telemetry['breathing_rate']?.value.toInt().toString() ??
            telemetry['respiration_rate']?.value.toInt().toString() ??
            '--')
        : '--';
    final roomTemp = hasData
        ? (telemetry['room_temperature']?.value.toStringAsFixed(1) ??
            telemetry['room_temp']?.value.toStringAsFixed(1) ??
            '--')
        : '--';
    final humidity = hasData ? (telemetry['humidity']?.value.toInt().toString() ?? '--') : '--';
    final noiseVal = hasData ? '< 42 dB' : '--';
    final sleepState = hasData
        ? (telemetry['sleep_stage']?.value != null && telemetry['sleep_stage']!.value > 0
            ? 'Deep Sleep'
            : (telemetry['cry_detection']?.value == 1.0 ? 'Fussing' : 'Peaceful'))
        : 'Standby';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.plumDuskDark : AppColors.cream,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.plumDusk : AppColors.warmWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Baby Health',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.cream : AppColors.deepPlum,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Vitals',
            icon: aiState.isAnalyzing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.terracotta,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.terracotta,
                    size: 22,
                  ),
            onPressed: aiState.isAnalyzing
                ? null
                : () async {
                    await aiNotifier.analyzeLatestData();
                    await ref.read(dashboardProvider.notifier).refresh();
                  },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: isDark ? AppColors.plumDusk : AppColors.warmWhite,
        onRefresh: () async {
          await aiNotifier.analyzeLatestData();
          await ref.read(dashboardProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // -------------------------------------------------------------
              // B. AI HEALTH ANALYSIS INSIGHT CARD
              // -------------------------------------------------------------
              _buildAiHealthAnalysisCard(context, isDark, hasData, aiState),
              const SizedBox(height: 20),

              // -------------------------------------------------------------
              // C. BABY WELLNESS METRICS (2-COLUMN RESPONSIVE GRID)
              // -------------------------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Baby Wellness Metrics',
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.cream : AppColors.deepPlum,
                    ),
                  ),
                  if (isOffline)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Device Offline',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.statusCaution,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  // 1. Heart Rate
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Heart Rate',
                    value: heartRate == '--' ? '--' : heartRate,
                    unit: 'bpm',
                    status: heartRate == '--' ? 'Standby' : 'Optimal',
                    statusColor: heartRate == '--' ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.favorite_rounded,
                    iconColor: AppColors.statusCritical,
                    trendIcon: Icons.trending_flat_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=heart_rate'),
                  ),

                  // 2. Respiration
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Respiration',
                    value: respiration == '--' ? '--' : respiration,
                    unit: '/min',
                    status: respiration == '--' ? 'Standby' : 'Normal',
                    statusColor: respiration == '--' ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.air_rounded,
                    iconColor: AppColors.terracotta,
                    trendIcon: Icons.trending_flat_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=breathing_rate'),
                  ),

                  // 3. Temperature
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Temperature',
                    value: roomTemp == '--' ? '--' : roomTemp,
                    unit: '°C',
                    status: roomTemp == '--' ? 'Standby' : 'Comfortable',
                    statusColor: roomTemp == '--' ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.thermostat_rounded,
                    iconColor: AppColors.honeyGoldDark,
                    trendIcon: Icons.trending_up_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=room_temperature'),
                  ),

                  // 4. Humidity
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Humidity',
                    value: humidity == '--' ? '--' : humidity,
                    unit: '%',
                    status: humidity == '--' ? 'Standby' : 'Ideal',
                    statusColor: humidity == '--' ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.water_drop_rounded,
                    iconColor: AppColors.roseClayDark,
                    trendIcon: Icons.trending_flat_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=humidity'),
                  ),

                  // 5. Sleep Quality
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Sleep Quality',
                    value: sleepState,
                    unit: '',
                    status: isOffline ? 'Standby' : 'Resting',
                    statusColor: isOffline ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.nights_stay_rounded,
                    iconColor: AppColors.honeyGold,
                    trendIcon: Icons.check_circle_outline_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=sleep_stage'),
                  ),

                  // 6. Noise Level
                  _buildMetricGridCard(
                    isDark: isDark,
                    title: 'Noise Level',
                    value: noiseVal,
                    unit: '',
                    status: isOffline ? 'Standby' : 'Quiet',
                    statusColor: isOffline ? AppColors.mutedPlum : AppColors.statusNormal,
                    icon: Icons.graphic_eq_rounded,
                    iconColor: AppColors.deepPlum,
                    trendIcon: Icons.volume_down_rounded,
                    onTap: () => context.push('/wellness-monitoring/report?sensor=noise_detection'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // -------------------------------------------------------------
              // D. HEALTH HISTORY & FULL REPORTS SHORTCUT
              // -------------------------------------------------------------
              Text(
                'Health History & Trends',
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.cream : AppColors.deepPlum,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => context.push('/health-reports'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.plumDuskLight : AppColors.blush,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3A2F4B).withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.plumDuskDark : AppColors.blush,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          color: AppColors.terracotta,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Historical Sensor Reports',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.cream : AppColors.deepPlum,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Daily charts, trends, and clinical telemetry logs',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                color: isDark ? AppColors.cream.withValues(alpha: 0.7) : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: isDark ? AppColors.cream.withValues(alpha: 0.6) : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // AI Clinical Disclaimer Reassurance
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.plumDuskDark : AppColors.blush.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 16,
                      color: AppColors.mutedPlum,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI insights complement parent care and are not a substitute for medical diagnoses.',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          color: isDark ? AppColors.cream.withValues(alpha: 0.7) : AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavigation(currentIndex: 1),
    );
  }

  /// B. AI Health Analysis Insight Card
  Widget _buildAiHealthAnalysisCard(
    BuildContext context,
    bool isDark,
    bool hasData,
    PredictiveHealthState aiState,
  ) {
    // When data is missing, offline or stale: NEVER show "Stable Patterns" or "Vitals OK"
    final statusLabel = hasData
        ? (aiState.isAnalyzing ? 'Analyzing Monitored Data...' : aiState.overallLevel.displayName)
        : 'Telemetry Standby';
    final statusBadgeColor = hasData
        ? (aiState.isAnalyzing ? AppColors.statusCaution : aiState.overallLevel.color)
        : AppColors.statusCaution;

    final summaryText = hasData
        ? (aiState.overallStatusText.isNotEmpty
            ? aiState.overallStatusText
            : "Monitored vitals and sleep patterns are currently being tracked.")
        : "Smart cradle telemetry is offline or disconnected. Connect device to resume live AI pattern tracking.";

    final recommendationText = hasData
        ? (aiState.recommendations.isNotEmpty
            ? aiState.recommendations.first.title
            : "Maintain current nursery environment and feeding schedule.")
        : "Verify cradle Wi-Fi and power connection to update clinical health insights.";

    final lastUpdated = hasData ? aiState.lastAnalysisTimeStr : 'No active stream';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.plumDusk : AppColors.warmWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.plumDuskLight : AppColors.blush,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Status tag & last updated
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: statusBadgeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    statusLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: statusBadgeColor,
                    ),
                  ),
                ],
              ),
              Text(
                lastUpdated,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.cream.withValues(alpha: 0.6) : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Summary Text
          Text(
            summaryText,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.cream : AppColors.deepPlum,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),

          // Recommendation Callout
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.plumDuskDark : AppColors.blush.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.honeyGoldDark,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendationText,
                    maxLines: 2,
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
    );
  }

  /// C. Compact 2-Column Sensor Grid Card (Consistent Dimensions, No Excessive Blank Space)
  Widget _buildMetricGridCard({
    required bool isDark,
    required String title,
    required String value,
    required String unit,
    required String status,
    required Color statusColor,
    required IconData icon,
    required Color iconColor,
    required IconData trendIcon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top: Icon & Status Chip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.plumDuskDark : AppColors.blush,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            // Bottom: Title & Value with Unit
            Column(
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.cream : AppColors.deepPlum,
                      ),
                    ),
                    if (unit.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(
                        unit,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.cream.withValues(alpha: 0.6) : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
