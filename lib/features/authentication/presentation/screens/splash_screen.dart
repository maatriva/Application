import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/widgets/clay/clay.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moonRiseController;
  late final Animation<double> _moonRiseAnimation;

  @override
  void initState() {
    super.initState();
    _moonRiseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _moonRiseAnimation = CurvedAnimation(
      parent: _moonRiseController,
      curve: Curves.easeOutBack,
    );

    _moonRiseController.forward();
  }

  @override
  void dispose() {
    _moonRiseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final reduceMotion = MotionUtils.shouldReduceMotion(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background celestial atmosphere
          const CelestialBackground(),

          // Centered branding & rising moon
          SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rising 3D Plump Clay Moon
                    AnimatedBuilder(
                      animation: _moonRiseController,
                      builder: (context, child) {
                        final progress = reduceMotion
                            ? 1.0
                            : _moonRiseAnimation.value;
                        final offset = reduceMotion
                            ? 0.0
                            : (1.0 - progress) * 60;
                        return Transform.translate(
                          offset: Offset(0, offset),
                          child: Opacity(
                            opacity: reduceMotion
                                ? 1.0
                                : _moonRiseController.value.clamp(0.0, 1.0),
                            child: child,
                          ),
                        );
                      },
                      child: Semantics(
                        label: 'Maatriva Smiling Celestial Clay Moon',
                        child: Container(
                          width: 140.r,
                          height: 140.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: clay.moonGold.withValues(alpha: 0.35),
                                blurRadius: 40,
                                spreadRadius: 8,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const ClayMoon(size: 130),
                        ),
                      ),
                    ),
                    SizedBox(height: 36.h),

                    // App Title
                    Text(
                      'MAATRIVA',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3.0,
                        color: clay.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    // Tagline
                    Text(
                      'GENTLE CELESTIAL NURSERY',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.2,
                        color: clay.textSecondary,
                      ),
                    ),
                    SizedBox(height: 52.h),

                    // Soft Clay Progress Indicator
                    Semantics(
                      label: 'Loading nursery status',
                      child: SizedBox(
                        width: 32.r,
                        height: 32.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 3.0,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            clay.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
