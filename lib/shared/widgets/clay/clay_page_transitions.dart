import 'package:flutter/material.dart';
import '../../../core/theme/motion_provider.dart';

/// Celestial page transition builder:
/// - Shared-axis fade, scale, and slight rotateY.
/// - ~350ms duration with Curves.easeOutCubic.
/// - Falls back to a simple opacity fade if Reduce Motion is enabled.
class ClayPageTransitionBuilder extends PageTransitionsBuilder {
  const ClayPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    if (reduceMotion) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final scale = 0.94 + 0.06 * curved.value;
        final rotateY = (1.0 - curved.value) * 0.06; // Subtle rotateY in radians

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(rotateY)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          child: Opacity(
            opacity: curved.value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Helper for staggered card/list entrances with 60ms interval per item.
class ClayStaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;
  final Duration staggerDuration;

  const ClayStaggeredEntrance({
    super.key,
    required this.child,
    required this.index,
    this.baseDelay = Duration.zero,
    this.staggerDuration = const Duration(milliseconds: 60),
  });

  @override
  State<ClayStaggeredEntrance> createState() => _ClayStaggeredEntranceState();
}

class _ClayStaggeredEntranceState extends State<ClayStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_fadeAnimation);

    final delay = widget.baseDelay + (widget.staggerDuration * widget.index);
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    if (reduceMotion) {
      return widget.child;
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}
