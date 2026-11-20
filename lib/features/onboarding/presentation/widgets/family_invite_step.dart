import 'package:flutter/material.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';
import 'onboarding_progress_bar.dart';

class FamilyInviteStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onInvite;
  final VoidCallback onSkip;

  const FamilyInviteStep({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.isLoading,
    this.errorMessage,
    required this.onInvite,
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
                  const OnboardingProgressBar(currentStep: 4),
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
              const SizedBox(height: 20),

              // Illustration
              const Center(
                child: FloatingClay(
                  distance: 5,
                  duration: Duration(seconds: 4),
                  child: ProceduralHeart(size: 110),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                l10n.onboardingInviteFamilyTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: clay.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingInviteFamilySubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  height: 1.4,
                  color: clay.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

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

              // Caregiver Name
              ClayTextField(
                controller: nameController,
                label: 'Caregiver or Grandparent Name',
                hintText: 'e.g. Priya or Dadi',
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),

              // Caregiver Phone
              ClayTextField(
                controller: phoneController,
                label: l10n.parentPhoneLabel,
                hintText: l10n.parentPhoneHint,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_rounded,
              ),
              const SizedBox(height: 32),

              // Complete Onboarding
              ClayButton(
                text: l10n.finish,
                icon: Icons.check_circle_rounded,
                variant: ClayButtonVariant.primary,
                isLoading: isLoading,
                onPressed: onInvite,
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
