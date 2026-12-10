import 'package:flutter/material.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';
import 'onboarding_progress_bar.dart';

class CradlePairingStep extends StatelessWidget {
  final TextEditingController controller;
  final GlobalKey<FormState> formKey;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onPair;
  final VoidCallback onSkip;

  const CradlePairingStep({
    super.key,
    required this.controller,
    required this.formKey,
    required this.isLoading,
    this.errorMessage,
    required this.onPair,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const OnboardingProgressBar(currentStep: 2),
                  TextButton(
                    onPressed: onSkip,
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
              const SizedBox(height: 24),

              // Procedural Cradle Illustration Hero
              const Center(
                child: FloatingClay(
                  distance: 6,
                  duration: Duration(seconds: 4),
                  child: ProceduralCradle(size: 140),
                ),
              ),
              const SizedBox(height: 24),

              // Title and Subtitle
              Text(
                l10n.onboardingPairCradleTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: clay.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.onboardingPairCradleSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  height: 1.4,
                  color: clay.textSecondary,
                ),
              ),
              const SizedBox(height: 28),

              // Error banner if any
              if (errorMessage != null) ...[
                ClayCard(
                  elevation: 2,
                  surfaceColor: clay.danger.withValues(alpha: 0.12),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: clay.danger,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            color: clay.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Key Input Field
              ClayTextField(
                controller: controller,
                label: l10n.deviceKeyLabel,
                hintText: l10n.deviceKeyHint,
                helperText: l10n.deviceKeyHelper,
                prefixIcon: Icons.qr_code_scanner_rounded,
                textCapitalization: TextCapitalization.characters,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter the cradle registration key';
                  }
                  if (val.trim().length < 4) {
                    return 'Registration key is too short';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Actions
              ClayButton(
                text: l10n.pairCradleButton,
                icon: Icons.link_rounded,
                variant: ClayButtonVariant.primary,
                isLoading: isLoading,
                onPressed: onPair,
              ),
              const SizedBox(height: 12),
              ClayButton(
                text: l10n.skipForNow,
                variant: ClayButtonVariant.ghost,
                onPressed: onSkip,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
