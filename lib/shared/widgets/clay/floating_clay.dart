import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/motion_provider.dart';

/// Interactive idle floating container featuring a sine-based vertical bob
/// and gentle rotational oscillation (4–6s cycle).
///
/// Automatically pauses when the app is backgrounded and disables motion
/// when Reduce Motion is requested.
class FloatingClay extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double verticalDistance;
  final double? distance;
  final double maxRotationDegrees;
  final bool enabled;

  const FloatingClay({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 5),
    this.verticalDistance = 8.0,
    this.distance,
    this.maxRotationDegrees = 2.5,
    this.enabled = true,
  });

  @override
  State<FloatingClay> createState() => _FloatingClayState();
}

class _FloatingClayState extends State<FloatingClay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _controller = AnimationController(vsync: this, duration: widget.duration);

    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (_controller.isAnimating) _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (widget.enabled && !_controller.isAnimating) {
        _controller.repeat();
      }
    }
  }

  @override
  void didUpdateWidget(covariant FloatingClay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled) {
        if (!_controller.isAnimating) _controller.repeat();
      } else {
        if (_controller.isAnimating) _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    if (!widget.enabled || reduceMotion) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value * 2 * math.pi;
        final effDist = widget.distance ?? widget.verticalDistance;
        final dy = math.sin(progress) * effDist;
        final rotation =
            math.sin(progress) * (widget.maxRotationDegrees * math.pi / 180.0);

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: rotation, child: child),
        );
      },
      child: widget.child,
    );
  }
}
