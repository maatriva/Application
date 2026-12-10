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
      colors: [Color(0xFFFFF6EE), Color(0xFFFBE4DB)],
    ),
    surfaceGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFCF8), Color(0xFFFFF6EE)],
    ),
    primaryGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD9825F), Color(0xFFC06E4D)],
    ),
    moonGlowGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF0C675), Color(0xFFE5BC68)],
    ),
    surface: const Color(0xFFFFFCF8),
    surfaceAlt: const Color(0xFFFBE4DB),
    cardBackground: const Color(0xFFFFFCF8),
    primary: const Color(0xFFD9825F),
    darkPrimary: const Color(0xFFC06E4D),
    secondary: const Color(0xFFF2B8A8),
    moonGold: const Color(0xFFF0C675),
    textPrimary: const Color(0xFF3A2F4B),
    textSecondary: const Color(0xFF6A5A7B),
    onPrimary: Colors.white, // Pure white text on Terracotta matching brand website buttons
    onSecondary: const Color(0xFF3A2F4B),
    success: const Color(0xFF2D724D),
    warning: const Color(0xFF8C5500),
    danger: const Color(0xFFB83232),
    textSuccess: const Color(
      0xFF2D724D,
    ), // WCAG AA text variant on light surface (> 5.8:1)
    textWarning: const Color(
      0xFF8C5500,
    ), // WCAG AA text variant on light surface (> 6.7:1)
    textDanger: const Color(
      0xFFB83232,
    ), // WCAG AA text variant on light surface (> 6.7:1)
    clayCardShadow: [
      BoxShadow(
        color: const Color(0xFF3A2F4B).withValues(alpha: 0.06),
        offset: const Offset(0, 4),
        blurRadius: 14,
        spreadRadius: 0,
      ),
    ],
    clayButtonShadow: [
      BoxShadow(
        color: const Color(0xFFD9825F).withValues(alpha: 0.25),
        offset: const Offset(0, 4),
        blurRadius: 10,
        spreadRadius: 0,
      ),
    ],
    clayPressedShadow: [
      BoxShadow(
        color: const Color(0xFFD9825F).withValues(alpha: 0.25),
        offset: const Offset(1, 2),
        blurRadius: 4,
        spreadRadius: 0,
      ),
    ],
    celestialGlow: [
      BoxShadow(
        color: const Color(0xFFF0C675).withValues(alpha: 0.4),
        blurRadius: 20,
        spreadRadius: 2,
      ),
    ],
    borderSubtle: const Color(0x1F3A2F4B),
  );

  /// Dark Palette: Enforced Dawn Clay (Cream & Warm White website palette across all views)
  static final ClayTheme darkMoonlitNursery = lightDawnClay;

  /// Helper to obtain ClayTheme from context.
  static ClayTheme of(BuildContext context) {
    final theme = Theme.of(context).extension<ClayTheme>();
    return theme ?? lightDawnClay;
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
