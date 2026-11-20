import 'package:flutter/material.dart';
import 'clay_theme.dart';
import 'clay_typography.dart';
import '../../shared/widgets/clay/clay_page_transitions.dart';

/// Central theme definition connecting Material 3 to the Maatriva Celestial Clay Design System.
class AppTheme {
  AppTheme._();

  /// Light: Dawn Clay Theme
  static ThemeData get lightTheme {
    final clay = ClayTheme.lightDawnClay;
    final textTheme = ClayTypography.lightTextTheme(
      clay.textPrimary,
      clay.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFFFF6EC),
      extensions: [clay],
      colorScheme: ColorScheme.light(
        primary: clay.primary,
        onPrimary: clay.onPrimary,
        secondary: clay.secondary,
        onSecondary: clay.onSecondary,
        surface: clay.surface,
        onSurface: clay.textPrimary,
        error: clay.danger,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: clay.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
          side: BorderSide(
            color: clay.borderSubtle,
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: clay.primary,
          foregroundColor: clay.onPrimary,
          elevation: 0,
          minimumSize: const Size(
            ClayGeometry.minTouchTarget,
            ClayGeometry.minTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClayGeometry.buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: ClayTypography.labelLarge(color: clay.onPrimary),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ClayGeometry.sheetRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: clay.surfaceAlt,
        labelStyle: ClayTypography.labelMedium(color: clay.textPrimary),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ClayPageTransitionBuilder(),
          TargetPlatform.iOS: ClayPageTransitionBuilder(),
        },
      ),
    );
  }

  /// Dark: Moonlit Nursery Theme
  static ThemeData get darkTheme {
    final clay = ClayTheme.darkMoonlitNursery;
    final textTheme = ClayTypography.darkTextTheme(
      clay.textPrimary,
      clay.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF14112B),
      extensions: [clay],
      colorScheme: ColorScheme.dark(
        primary: clay.primary,
        onPrimary: clay.onPrimary,
        secondary: clay.secondary,
        onSecondary: clay.onSecondary,
        surface: clay.surface,
        onSurface: clay.textPrimary,
        error: clay.danger,
        onError: const Color(0xFF14112B),
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: clay.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
          side: BorderSide(
            color: clay.borderSubtle,
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: clay.primary,
          foregroundColor: clay.onPrimary,
          elevation: 0,
          minimumSize: const Size(
            ClayGeometry.minTouchTarget,
            ClayGeometry.minTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClayGeometry.buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: ClayTypography.labelLarge(color: clay.onPrimary),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ClayGeometry.sheetRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: clay.surfaceAlt,
        labelStyle: ClayTypography.labelMedium(color: clay.textPrimary),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ClayPageTransitionBuilder(),
          TargetPlatform.iOS: ClayPageTransitionBuilder(),
        },
      ),
    );
  }
}
