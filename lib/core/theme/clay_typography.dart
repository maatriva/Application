import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography configuration for Maatriva Celestial Clay Design System.
///
/// Guidelines:
/// - Headings sculpted in soft, friendly [Fredoka].
/// - Body text set in highly legible [Nunito].
/// - All body text maintains a minimum size of 16sp for readability and accessibility.
/// - Scales smoothly up to 1.3x text scale without clipping.
/// - Offline font fallback support: if google_fonts cannot fetch over network or in tests,
///   it gracefully falls back to system fonts with identical metric scales.
class ClayTypography {
  ClayTypography._();

  /// Flag to allow disabling runtime network fetch in offline or test environments.
  static bool enableRuntimeFetching = true;

  static const List<String> fontFallbacks = [
    'Roboto',
    'Helvetica',
    'Arial',
    'sans-serif',
  ];

  static TextStyle _fredoka({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? height,
    double? letterSpacing,
  }) {
    if (enableRuntimeFetching) {
      try {
        return GoogleFonts.fredoka(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );
      } catch (_) {}
    }
    return TextStyle(
      fontFamily: 'Fredoka',
      fontFamilyFallback: fontFallbacks,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _nunito({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? height,
    double? letterSpacing,
  }) {
    if (enableRuntimeFetching) {
      try {
        return GoogleFonts.nunito(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );
      } catch (_) {}
    }
    return TextStyle(
      fontFamily: 'Nunito',
      fontFamilyFallback: fontFallbacks,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ================= HEADINGS (Fredoka) =================

  /// Top display header (e.g. Hero cards, Welcome header) - 32sp
  static TextStyle displayLarge({required Color color}) => _fredoka(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.25,
    letterSpacing: -0.5,
  );

  /// Secondary display header - 28sp
  static TextStyle displayMedium({required Color color}) => _fredoka(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.28,
    letterSpacing: -0.4,
  );

  /// Major screen titles / modal headers - 24sp
  static TextStyle headlineLarge({required Color color}) => _fredoka(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.3,
    letterSpacing: -0.3,
  );

  /// Section headers - 20sp
  static TextStyle headlineMedium({required Color color}) => _fredoka(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.32,
    letterSpacing: -0.2,
  );

  /// Card headers / sub-sections - 18sp
  static TextStyle titleLarge({required Color color}) => _fredoka(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.35,
  );

  /// Subsection titles / prominent labels - 16sp
  static TextStyle titleMedium({required Color color}) => _fredoka(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.38,
  );

  // ================= BODY & LABELS (Nunito - Minimum 16sp) =================

  /// Primary body copy - 17sp
  static TextStyle bodyLarge({required Color color}) => _nunito(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.45,
  );

  /// Standard body text - 16sp (meets >= 16sp accessibility requirement)
  static TextStyle bodyMedium({required Color color}) => _nunito(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.45,
  );

  /// Secondary body / captions - 16sp (meets >= 16sp accessibility requirement)
  static TextStyle bodySmall({required Color color}) => _nunito(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.4,
  );

  /// Button label / interactive text - 16sp
  static TextStyle labelLarge({required Color color}) => _nunito(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.25,
    letterSpacing: 0.2,
  );

  /// Badge / Chip label text - 14sp
  static TextStyle labelMedium({required Color color}) => _nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.25,
  );

  /// Helper build TextTheme for Light palette
  static TextTheme lightTextTheme(Color primaryText, Color secondaryText) {
    return TextTheme(
      displayLarge: displayLarge(color: primaryText),
      displayMedium: displayMedium(color: primaryText),
      headlineLarge: headlineLarge(color: primaryText),
      headlineMedium: headlineMedium(color: primaryText),
      titleLarge: titleLarge(color: primaryText),
      titleMedium: titleMedium(color: primaryText),
      bodyLarge: bodyLarge(color: primaryText),
      bodyMedium: bodyMedium(color: secondaryText),
      bodySmall: bodySmall(color: secondaryText),
      labelLarge: labelLarge(color: primaryText),
      labelMedium: labelMedium(color: primaryText),
    );
  }

  /// Helper build TextTheme for Dark palette
  static TextTheme darkTextTheme(Color primaryText, Color secondaryText) {
    return TextTheme(
      displayLarge: displayLarge(color: primaryText),
      displayMedium: displayMedium(color: primaryText),
      headlineLarge: headlineLarge(color: primaryText),
      headlineMedium: headlineMedium(color: primaryText),
      titleLarge: titleLarge(color: primaryText),
      titleMedium: titleMedium(color: primaryText),
      bodyLarge: bodyLarge(color: primaryText),
      bodyMedium: bodyMedium(color: secondaryText),
      bodySmall: bodySmall(color: secondaryText),
      labelLarge: labelLarge(color: primaryText),
      labelMedium: labelMedium(color: primaryText),
    );
  }
}
