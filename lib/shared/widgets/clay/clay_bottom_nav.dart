import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_material.dart';

class ClayBottomNavItem {
  final Widget icon;
  final Widget? activeIcon;
  final String label;

  const ClayBottomNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

/// A floating sculpted clay bottom navigation bar with 28dp radius,
/// pill-shaped active tab indicator, and generous 48dp touch targets.
class ClayBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<ClayBottomNavItem> items;
  final EdgeInsetsGeometry margin;

  const ClayBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return SafeArea(
      child: Container(
        margin: margin,
        height: 68,
        decoration: BoxDecoration(
          color: clay.surface,
          gradient: clay.surfaceGradient,
          borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
          border: ClayMaterial.rimLight(context),
          boxShadow: ClayMaterial.outerShadow(context),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == currentIndex;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  ClayMaterial.triggerHaptic();
                  onTap(index);
                },
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? clay.primary.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(ClayGeometry.chipRadius),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        isSelected
                            ? (item.activeIcon ?? item.icon)
                            : item.icon,
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: ClayTypography.labelMedium(
                            color: isSelected
                                ? clay.primary
                                : clay.textSecondary,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
