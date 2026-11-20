import 'package:flutter/material.dart';

/// Geometry constants for the Maatriva Celestial Clay Design System.
class ClayGeometry {
  ClayGeometry._();

  static const double cardRadius = 28.0;
  static const double buttonRadius = 24.0;
  static const double chipRadius = 999.0;
  static const double sheetRadius = 32.0;

  static const double minTouchTarget = 48.0;

  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;
}

/// Comprehensive ThemeExtension implementing the Celestial Clay Design Tokens
/// across Dawn Clay (Light) and Moonlit Nursery (Dark) palettes.
class ClayTheme extends ThemeExtension<ClayTheme> {
  // Gradients
  final LinearGradient backgroundGradient;
  final LinearGradient surfaceGradient;
  final LinearGradient primaryGradient;
  final LinearGradient moonGlowGradient;

  // Surfaces
  final Color surface;
  final Color surfaceAlt;
  final Color cardBackground;

  // Primary & Accent Brand Tokens
  final Color primary;
  final Color darkPrimary;
  final Color secondary;
  final Color moonGold;

  // Text & Typography Pairings
  final Color textPrimary;
  final Color textSecondary;
  final Color onPrimary;
  final Color onSecondary;

  // Semantic Feedback & Alerts
  final Color success;
  final Color warning;
  final Color danger;

  // Accessible Text Variants (guaranteed >= 4.5:1 against light surfaces)
  final Color textSuccess;
  final Color textWarning;
  final Color textDanger;

  // Tactile Clay Shadows
  final List<BoxShadow> clayCardShadow;
  final List<BoxShadow> clayButtonShadow;
  final List<BoxShadow> clayPressedShadow;
  final List<BoxShadow> celestialGlow;

  // Borders & Accents
  final Color borderSubtle;

  const ClayTheme({
    required this.backgroundGradient,
    required this.surfaceGradient,
    required this.primaryGradient,
    required this.moonGlowGradient,
    required this.surface,
    required this.surfaceAlt,
    required this.cardBackground,
    required this.primary,
    required this.darkPrimary,
    required this.secondary,
    required this.moonGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.onPrimary,
    required this.onSecondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.textSuccess,
    required this.textWarning,
    required this.textDanger,
    required this.clayCardShadow,
    required this.clayButtonShadow,
    required this.clayPressedShadow,
    required this.celestialGlow,
    required this.borderSubtle,
  });

  /// Light Palette: Dawn Clay
  /// Warm sunrise nursery sculpted from soft clay with pillowy glows.
  static final ClayTheme lightDawnClay = ClayTheme(
    backgroundGradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFF6EC), Color(0xFFFFE9DC)],
    ),
    surfaceGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFFFF), Color(0xFFFFF1E6)],
    ),
    primaryGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF59E6B), Color(0xFFD9743F)],
    ),
    moonGlowGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFE08A), Color(0xFFFFD86B)],
    ),
    surface: const Color(0xFFFFFFFF),
    surfaceAlt: const Color(0xFFFFF1E6),
    cardBackground: const Color(0xFFFFFFFF),
    primary: const Color(0xFFF59E6B),
    darkPrimary: const Color(0xFFD9743F),
    secondary: const Color(0xFFB9A8F0),
    moonGold: const Color(0xFFFFD86B),
    textPrimary: const Color(0xFF2E2A5C),
    textSecondary: const Color(0xFF5B5780),
    onPrimary: const Color(
      0xFF2E2A5C,
    ), // Dark purple on peach button passes WCAG AA (> 6:1)
    onSecondary: const Color(0xFF2E2A5C),
    success: const Color(0xFF4FA77A),
    warning: const Color(0xFFE8A317),
    danger: const Color(0xFFE5484D),
    textSuccess: const Color(
      0xFF2B7850,
    ), // WCAG AA text variant on light surface (> 5.2:1)
    textWarning: const Color(
      0xFF945F00,
    ), // WCAG AA text variant on light surface (> 5.4:1)
    textDanger: const Color(
      0xFFC73238,
    ), // WCAG AA text variant on light surface (> 4.8:1)
    clayCardShadow: [
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.9),
        offset: const Offset(-4, -4),
        blurRadius: 10,
        spreadRadius: 1,
      ),
      BoxShadow(
        color: const Color(0xFFD9B99E).withValues(alpha: 0.35),
        offset: const Offset(5, 7),
        blurRadius: 14,
        spreadRadius: 0,
      ),
    ],
    clayButtonShadow: [
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.85),
        offset: const Offset(-3, -3),
        blurRadius: 6,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: const Color(0xFFD9743F).withValues(alpha: 0.4),
        offset: const Offset(3, 5),
        blurRadius: 10,
        spreadRadius: 0,
      ),
    ],
    clayPressedShadow: [
      BoxShadow(
        color: const Color(0xFFD9743F).withValues(alpha: 0.25),
        offset: const Offset(1, 2),
        blurRadius: 4,
        spreadRadius: 0,
      ),
    ],
    celestialGlow: [
      BoxShadow(
        color: const Color(0xFFFFD86B).withValues(alpha: 0.45),
        blurRadius: 20,
        spreadRadius: 2,
      ),
    ],
    borderSubtle: const Color(0xFFFFE3D1),
  );

  /// Dark Palette: Moonlit Nursery
  /// Cozy midnight sky nursery sculpted from luminous clay with celestial gold moon highlights.
  static final ClayTheme darkMoonlitNursery = ClayTheme(
    backgroundGradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF14112B), Color(0xFF241B4B)],
    ),
    surfaceGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2F2760), Color(0xFF3A3175)],
    ),
    primaryGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFB88C), Color(0xFFF59E6B)],
    ),
    moonGlowGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFF2D0), Color(0xFFFFE08A)],
    ),
    surface: const Color(0xFF2F2760),
    surfaceAlt: const Color(0xFF3A3175),
    cardBackground: const Color(0xFF2F2760),
    primary: const Color(0xFFFFB88C),
    darkPrimary: const Color(0xFFE58F60),
    secondary: const Color(0xFFCFC3F5),
    moonGold: const Color(0xFFFFE08A),
    textPrimary: const Color(0xFFFFF2E3),
    textSecondary: const Color(0xFFCFC8E8),
    onPrimary: const Color(
      0xFF14112B,
    ), // Deep navy on peach button passes WCAG AA (> 10:1)
    onSecondary: const Color(0xFF14112B),
    success: const Color(0xFF9ED8B5),
    warning: const Color(0xFFFFC857),
    danger: const Color(0xFFFF7A7A),
    textSuccess: const Color(
      0xFF9ED8B5,
    ), // WCAG AA text variant on dark surface (> 8.4:1)
    textWarning: const Color(
      0xFFFFC857,
    ), // WCAG AA text variant on dark surface (> 8.6:1)
    textDanger: const Color(
      0xFFFF7A7A,
    ), // WCAG AA text variant on dark surface (> 5.3:1)
    clayCardShadow: [
      BoxShadow(
        color: const Color(0xFF4A3E8A).withValues(alpha: 0.4),
        offset: const Offset(-3, -3),
        blurRadius: 8,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: const Color(0xFF090717).withValues(alpha: 0.7),
        offset: const Offset(4, 7),
        blurRadius: 14,
        spreadRadius: 0,
      ),
    ],
    clayButtonShadow: [
      BoxShadow(
        color: const Color(0xFFFFD8BF).withValues(alpha: 0.35),
        offset: const Offset(-2, -2),
        blurRadius: 6,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: const Color(0xFF090717).withValues(alpha: 0.6),
        offset: const Offset(3, 5),
        blurRadius: 10,
        spreadRadius: 0,
      ),
    ],
    clayPressedShadow: [
      BoxShadow(
        color: const Color(0xFF090717).withValues(alpha: 0.8),
        offset: const Offset(1, 2),
        blurRadius: 4,
        spreadRadius: 0,
      ),
    ],
    celestialGlow: [
      BoxShadow(
        color: const Color(0xFFFFE08A).withValues(alpha: 0.35),
        blurRadius: 24,
        spreadRadius: 3,
      ),
    ],
    borderSubtle: const Color(0xFF453A80),
  );

  /// Helper to obtain ClayTheme from context.
  static ClayTheme of(BuildContext context) {
    final theme = Theme.of(context).extension<ClayTheme>();
    if (theme != null) return theme;
    return Theme.of(context).brightness == Brightness.dark
        ? darkMoonlitNursery
        : lightDawnClay;
  }

  @override
  ClayTheme copyWith({
    LinearGradient? backgroundGradient,
    LinearGradient? surfaceGradient,
    LinearGradient? primaryGradient,
    LinearGradient? moonGlowGradient,
    Color? surface,
    Color? surfaceAlt,
    Color? cardBackground,
    Color? primary,
    Color? darkPrimary,
    Color? secondary,
    Color? moonGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? onPrimary,
    Color? onSecondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? textSuccess,
    Color? textWarning,
    Color? textDanger,
    List<BoxShadow>? clayCardShadow,
    List<BoxShadow>? clayButtonShadow,
    List<BoxShadow>? clayPressedShadow,
    List<BoxShadow>? celestialGlow,
    Color? borderSubtle,
  }) {
    return ClayTheme(
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      surfaceGradient: surfaceGradient ?? this.surfaceGradient,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      moonGlowGradient: moonGlowGradient ?? this.moonGlowGradient,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      cardBackground: cardBackground ?? this.cardBackground,
      primary: primary ?? this.primary,
      darkPrimary: darkPrimary ?? this.darkPrimary,
      secondary: secondary ?? this.secondary,
      moonGold: moonGold ?? this.moonGold,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      onPrimary: onPrimary ?? this.onPrimary,
      onSecondary: onSecondary ?? this.onSecondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      textSuccess: textSuccess ?? this.textSuccess,
      textWarning: textWarning ?? this.textWarning,
      textDanger: textDanger ?? this.textDanger,
      clayCardShadow: clayCardShadow ?? this.clayCardShadow,
      clayButtonShadow: clayButtonShadow ?? this.clayButtonShadow,
      clayPressedShadow: clayPressedShadow ?? this.clayPressedShadow,
      celestialGlow: celestialGlow ?? this.celestialGlow,
      borderSubtle: borderSubtle ?? this.borderSubtle,
    );
  }

  @override
  ClayTheme lerp(ThemeExtension<ClayTheme>? other, double t) {
    if (other is! ClayTheme) return this;

    return ClayTheme(
      backgroundGradient: LinearGradient.lerp(
        backgroundGradient,
        other.backgroundGradient,
        t,
      )!,
      surfaceGradient: LinearGradient.lerp(
        surfaceGradient,
        other.surfaceGradient,
        t,
      )!,
      primaryGradient: LinearGradient.lerp(
        primaryGradient,
        other.primaryGradient,
        t,
      )!,
      moonGlowGradient: LinearGradient.lerp(
        moonGlowGradient,
        other.moonGlowGradient,
        t,
      )!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      darkPrimary: Color.lerp(darkPrimary, other.darkPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      moonGold: Color.lerp(moonGold, other.moonGold, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t)!,
      textWarning: Color.lerp(textWarning, other.textWarning, t)!,
      textDanger: Color.lerp(textDanger, other.textDanger, t)!,
      clayCardShadow: t < 0.5 ? clayCardShadow : other.clayCardShadow,
      clayButtonShadow: t < 0.5 ? clayButtonShadow : other.clayButtonShadow,
      clayPressedShadow: t < 0.5 ? clayPressedShadow : other.clayPressedShadow,
      celestialGlow: t < 0.5 ? celestialGlow : other.celestialGlow,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
    );
  }
}
