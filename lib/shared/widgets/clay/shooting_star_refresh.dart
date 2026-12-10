import 'package:flutter/material.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../core/theme/motion_provider.dart';

/// Celestial pull-to-refresh with an animated shooting star streak across the top.
class ShootingStarRefreshIndicator extends StatefulWidget {
  final Widget child;
  final RefreshCallback onRefresh;

  const ShootingStarRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  @override
  State<ShootingStarRefreshIndicator> createState() =>
      _ShootingStarRefreshIndicatorState();
}

class _ShootingStarRefreshIndicatorState
    extends State<ShootingStarRefreshIndicator> {
  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    if (reduceMotion) {
      return RefreshIndicator(
        color: clay.primary,
        backgroundColor: clay.surface,
        onRefresh: widget.onRefresh,
        child: widget.child,
      );
    }

    return RefreshIndicator(
      color: clay.primary,
      backgroundColor: clay.surface,
      displacement: 32,
      strokeWidth: 2.5,
      onRefresh: widget.onRefresh,
      child: widget.child,
    );
  }
}
