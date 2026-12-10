import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/clay_typography.dart';
import 'clay_material.dart';

class ClayBottomNavItem {
  final dynamic icon;
  final dynamic activeIcon;
  final String label;

  const ClayBottomNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

typedef ClayNavItem = ClayBottomNavItem;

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
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);

    return SafeArea(
      child: Container(
        margin: margin,
        height: 70,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? clay.primary.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        ClayGeometry.chipRadius,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildIcon(
                          isSelected
                              ? (item.activeIcon ?? item.icon)
                              : item.icon,
                          isSelected ? clay.primary : clay.textSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ClayTypography.labelMedium(
                            color: isSelected
                                ? clay.primary
                                : clay.textSecondary,
                          ).copyWith(fontSize: 10.5),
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

  Widget _buildIcon(dynamic icon, Color color) {
    if (icon is IconData) {
      return Icon(icon, size: 22, color: color);
    } else if (icon is Widget) {
      return icon;
    }
    return const SizedBox.shrink();
  }
}
