import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';
import 'onboarding_progress_bar.dart';

class BabySetupStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController dobController;
  final DateTime? selectedDob;
  final ValueChanged<DateTime> onDobSelected;
  final String gender;
  final ValueChanged<String> onGenderChanged;
  final TextEditingController weightController;
  final TextEditingController heightController;
  final String? bloodGroup;
  final ValueChanged<String?> onBloodGroupChanged;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSave;

  const BabySetupStep({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.dobController,
    required this.selectedDob,
    required this.onDobSelected,
    required this.gender,
    required this.onGenderChanged,
    required this.weightController,
    required this.heightController,
    required this.bloodGroup,
    required this.onBloodGroupChanged,
    required this.isLoading,
    this.errorMessage,
    required this.onSave,
  });

  @override
  State<BabySetupStep> createState() => _BabySetupStepState();
}

class _BabySetupStepState extends State<BabySetupStep> {
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.selectedDob ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      builder: (context, child) {
        final clay = ClayTheme.of(context);
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: clay.primary,
              onPrimary: Colors.white,
              surface: clay.surface,
              onSurface: clay.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      widget.onDobSelected(picked);
      widget.dobController.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [OnboardingProgressBar(currentStep: 3)],
              ),
              const SizedBox(height: 16),

              // Illustration
              const Center(
                child: FloatingClay(
                  distance: 5,
                  duration: Duration(seconds: 4),
                  child: ProceduralBottle(size: 110),
                ),
              ),
              const SizedBox(height: 18),

              // Title
              Text(
                l10n.onboardingAddBabyTitle,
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
                l10n.onboardingAddBabySubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  height: 1.4,
                  color: clay.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              if (widget.errorMessage != null) ...[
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
                          widget.errorMessage!,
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

              // Baby Name
              ClayTextField(
                controller: widget.nameController,
                label: l10n.babyNameLabel,
                hintText: l10n.babyNameHint,
                prefixIcon: Icons.child_care_rounded,
                textCapitalization: TextCapitalization.words,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter baby\'s name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date of Birth Field
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: ClayTextField(
                    controller: widget.dobController,
                    label: l10n.babyDobLabel,
                    hintText: l10n.babyDobHint,
                    prefixIcon: Icons.cake_rounded,
                    validator: (val) {
                      if (widget.selectedDob == null) {
                        return 'Please choose baby\'s birth date';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Gender Selector
              Text(
                l10n.babyGenderLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: clay.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClayChip(
                    label: l10n.babyGenderGirl,
                    icon: Icons.female_rounded,
                    isSelected: widget.gender == 'Female',
                    onSelected: () => widget.onGenderChanged('Female'),
                  ),
                  const SizedBox(width: 8),
                  ClayChip(
                    label: l10n.babyGenderBoy,
                    icon: Icons.male_rounded,
                    isSelected: widget.gender == 'Male',
                    onSelected: () => widget.onGenderChanged('Male'),
                  ),
                  const SizedBox(width: 8),
                  ClayChip(
                    label: l10n.babyGenderOther,
                    isSelected: widget.gender == 'Other',
                    onSelected: () => widget.onGenderChanged('Other'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Weight & Height
              Row(
                children: [
                  Expanded(
                    child: ClayTextField(
                      controller: widget.weightController,
                      label: l10n.babyWeightLabel,
                      hintText: l10n.babyWeightHint,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: Icons.scale_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClayTextField(
                      controller: widget.heightController,
                      label: l10n.babyHeightLabel,
                      hintText: l10n.babyHeightHint,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: Icons.straighten_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Blood Group (Optional)
              Text(
                l10n.babyBloodGroupLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: clay.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                      .map((bg) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ClayChip(
                            label: bg,
                            isSelected: widget.bloodGroup == bg,
                            onSelected: () {
                              widget.onBloodGroupChanged(
                                widget.bloodGroup == bg ? null : bg,
                              );
                            },
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
              const SizedBox(height: 28),

              // Save Action
              ClayButton(
                text: l10n.continueButton,
                icon: Icons.check_rounded,
                variant: ClayButtonVariant.primary,
                isLoading: widget.isLoading,
                onPressed: widget.onSave,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
