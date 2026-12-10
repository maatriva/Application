import 'package:flutter/material.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/widgets/clay/clay.dart';
import 'onboarding_progress_bar.dart';

class CelestialOnboardingWelcome extends StatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const CelestialOnboardingWelcome({
    super.key,
    required this.onContinue,
    required this.onSkip,
  });

  @override
  State<CelestialOnboardingWelcome> createState() =>
      _CelestialOnboardingWelcomeState();
}

class _CelestialOnboardingWelcomeState extends State<CelestialOnboardingWelcome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _riseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _riseAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Top Bar with Step Indicator & Skip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const OnboardingProgressBar(currentStep: 1),
                TextButton(
                  onPressed: widget.onSkip,
                  child: Text(
                    l10n.skip,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: clay.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(flex: 1),

            // Animated Rising Moon Hero
            AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final progress = reduceMotion ? 1.0 : _riseAnimation.value;
                final offsetY = reduceMotion ? 0.0 : (1.0 - progress) * 50;
                return Transform.translate(
                  offset: Offset(0, offsetY),
                  child: Opacity(
                    opacity: reduceMotion
                        ? 1.0
                        : _animController.value.clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: FloatingClay(
                duration: const Duration(seconds: 5),
                distance: 8,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: clay.moonGold.withValues(alpha: 0.35),
                        blurRadius: 40,
                        spreadRadius: 8,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const ClayMoon(size: 150),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Welcoming Titles
            Text(
              l10n.onboardingWelcomeTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: clay.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.onboardingWelcomeSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 15,
                  height: 1.45,
                  color: clay.textSecondary,
                ),
              ),
            ),
            const Spacer(flex: 2),

            // Action CTA
            ClayButton(
              text: l10n.continueButton,
              icon: Icons.arrow_forward_rounded,
              variant: ClayButtonVariant.primary,
              onPressed: widget.onContinue,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
