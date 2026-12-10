import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/models/vitals_telemetry.dart';
import '../../../../shared/widgets/clay/clay.dart';

class NightWatchScreen extends StatefulWidget {
  final String babyName;
  final String babyStatus;
  final Map<String, VitalsTelemetry>? telemetry;

  const NightWatchScreen({
    super.key,
    required this.babyName,
    required this.babyStatus,
    this.telemetry,
  });

  /// Check if local time is evening/night (after 18:30 or before 06:00)
  static bool isSunsetTime() {
    final now = DateTime.now();
    return now.hour >= 18 ||
        (now.hour == 18 && now.minute >= 30) ||
        now.hour < 6;
  }

  @override
  State<NightWatchScreen> createState() => _NightWatchScreenState();
}

class _NightWatchScreenState extends State<NightWatchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breatheController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Keep screen awake & hide status/nav bars during Night Watch
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _breatheController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    final hr = widget.telemetry?['heart_rate']?.value.toInt();
    final temp = widget.telemetry?['room_temp']?.value;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.plumDuskDark,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Indicator & Exit hint
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.terracottaSoft,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'NIGHT WATCH',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                            color: AppColors.terracottaSoft,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Tap to exit',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: AppColors.subtlePlum,
                      ),
                    ),
                  ],
                ),

                // Center: Ultra-dim Glowing Moon and Large Status
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _breatheController,
                      builder: (context, child) {
                        final opacity = reduceMotion
                            ? 0.45
                            : 0.35 + (_breatheController.value * 0.15);
                        return Opacity(opacity: opacity, child: child);
                      },
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: clay.moonGold.withValues(alpha: 0.25),
                              blurRadius: 40,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const ClayMoon(size: 130),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Large Calm Status
                    Text(
                      widget.babyName.isNotEmpty
                          ? '${widget.babyName} is ${widget.babyStatus.toLowerCase()}'
                          : 'Baby is ${widget.babyStatus.toLowerCase()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepPlum,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Everything is peaceful & safe',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 15,
                        color: AppColors.subtlePlum,
                      ),
                    ),
                  ],
                ),

                // Bottom Minimal Telemetry
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (hr != null)
                      _buildMetric(
                        label: 'HEART RATE',
                        value: '$hr bpm',
                        icon: Icons.favorite_rounded,
                      ),
                    if (temp != null)
                      _buildMetric(
                        label: 'ROOM TEMP',
                        value: '${temp.toStringAsFixed(1)}°C',
                        icon: Icons.thermostat_rounded,
                      ),
                    _buildMetric(
                      label: 'STATUS',
                      value: widget.babyStatus,
                      icon: Icons.nights_stay_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetric({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.subtlePlum, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 10,
            letterSpacing: 1.2,
            color: AppColors.subtlePlum,
          ),
        ),
      ],
    );
  }
}
