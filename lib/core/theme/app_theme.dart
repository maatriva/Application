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
      scaffoldBackgroundColor: const Color(0xFFFFF6EE), // Cream
      extensions: [clay],
      colorScheme: ColorScheme.light(
        primary: clay.primary, // Terracotta #D9825F
        onPrimary: clay.onPrimary, // Deep plum-cocoa #3A2F4B
        secondary: clay.secondary, // Rose clay #F2B8A8
        onSecondary: clay.onSecondary,
        tertiary: clay.moonGold, // Honey gold #F0C675
        onTertiary: clay.textPrimary,
        surface: clay.surface, // Warm white #FFFCF8
        onSurface: clay.textPrimary, // Deep plum-cocoa #3A2F4B
        surfaceContainerHighest: clay.surfaceAlt, // Blush #FBE4DB
        outline: clay.borderSubtle, // Deep plum at 12%
        error: clay.danger, // Clear coral-red #B83232
        onError: Colors.white,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: clay.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
          side: BorderSide(color: clay.borderSubtle, width: 1),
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
      scaffoldBackgroundColor: const Color(0xFF2A1D36), // Deep Plum Dusk scaffold
      extensions: [clay],
      colorScheme: ColorScheme.dark(
        primary: clay.primary, // Softened Terracotta #E29474
        onPrimary: clay.onPrimary, // Deep Plum #2A1D36
        secondary: clay.secondary, // Softened Rose clay #D99F90
        onSecondary: clay.onSecondary,
        tertiary: clay.moonGold, // Softened Honey gold #E5BC68
        onTertiary: clay.onPrimary,
        surface: clay.surface, // Plum dusk surface #3B2A4A
        onSurface: clay.textPrimary, // Cream #FFF6EE (never pure white!)
        surfaceContainerHighest: clay.surfaceAlt, // Lighter plum dusk #48345B
        outline: clay.borderSubtle, // Cream at 12%
        error: clay.danger, // Coral-red #FF7E7E
        onError: const Color(0xFF2A1D36),
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: clay.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClayGeometry.cardRadius),
          side: BorderSide(color: clay.borderSubtle, width: 1),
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
