import 'package:flutter/material.dart';
import '../../../../core/theme/clay_theme.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return Semantics(
      label: 'Onboarding step $currentStep of $totalSteps',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(totalSteps, (index) {
          final isActive = index == currentStep - 1;
          final isCompleted = index < currentStep - 1;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: isActive
                  ? clay.primary
                  : (isCompleted
                        ? clay.primary.withValues(alpha: 0.5)
                        : clay.surfaceAlt),
              borderRadius: BorderRadius.circular(999),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: clay.primary.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }
}
