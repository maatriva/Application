import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/models/alert_payload.dart';
import '../../../../shared/widgets/clay/clay.dart';

class EmergencyAlertOverlay extends StatefulWidget {
  final AlertPayload alert;
  final String babyName;
  final String? pediatricianPhone;
  final VoidCallback onViewCamera;
  final VoidCallback onDismiss;

  const EmergencyAlertOverlay({
    super.key,
    required this.alert,
    required this.babyName,
    this.pediatricianPhone,
    required this.onViewCamera,
    required this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required AlertPayload alert,
    required String babyName,
    String? pediatricianPhone,
    required VoidCallback onViewCamera,
    required VoidCallback onDismiss,
  }) {
    final view = View.maybeOf(context);
    if (view != null) {
      SemanticsService.sendAnnouncement(
        view,
        'Emergency Alert for $babyName: ${alert.message}',
        TextDirection.ltr,
      );
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => EmergencyAlertOverlay(
        alert: alert,
        babyName: babyName,
        pediatricianPhone: pediatricianPhone,
        onViewCamera: onViewCamera,
        onDismiss: onDismiss,
      ),
    );
  }

  @override
  State<EmergencyAlertOverlay> createState() => _EmergencyAlertOverlayState();
}

class _EmergencyAlertOverlayState extends State<EmergencyAlertOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _callPediatrician() async {
    final phone = widget.pediatricianPhone?.trim() ?? '+919876543210';
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1F0B0C),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 1),

                // Pulsing Emergency Beacon
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    final scale = reduceMotion
                        ? 1.0
                        : 1.0 + (_pulseAnimation.value * 0.08);
                    final glowRadius = reduceMotion
                        ? 20.0
                        : 20.0 + (_pulseAnimation.value * 24);

                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE53935),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFE53935,
                              ).withValues(alpha: 0.6),
                              blurRadius: glowRadius,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.emergency_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Emergency Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFFE53935),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    l10n.severityEmergency.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: Color(0xFFFF8A80),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Baby & Message Text
                Text(
                  widget.babyName.isNotEmpty
                      ? 'Immediate Attention for ${widget.babyName}'
                      : 'Immediate Attention Required',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.alert.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 15,
                    height: 1.45,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const Spacer(flex: 2),

                // Primary Emergency Actions
                ClayButton(
                  text: l10n.emergencyCallPediatrician,
                  icon: Icons.phone_in_talk_rounded,
                  variant: ClayButtonVariant.danger,
                  onPressed: _callPediatrician,
                ),
                const SizedBox(height: 14),
                ClayButton(
                  text: l10n.emergencyViewLiveVideo,
                  icon: Icons.videocam_rounded,
                  variant: ClayButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onViewCamera();
                  },
                ),
                const SizedBox(height: 14),
                ClayButton(
                  text: l10n.emergencyDismiss,
                  variant: ClayButtonVariant.ghost,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDismiss();
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
