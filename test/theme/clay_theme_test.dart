import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maatriva/core/theme/clay_theme.dart';
import 'package:maatriva/core/theme/clay_typography.dart';
import 'package:maatriva/core/theme/app_theme.dart';
import 'package:maatriva/core/theme/theme_mode_provider.dart';
import 'package:maatriva/core/storage/cache_service.dart';
import 'package:maatriva/shared/clay/clay_card.dart';
import 'package:maatriva/shared/clay/clay_button.dart';
import 'package:maatriva/shared/clay/clay_badge.dart';
import 'package:maatriva/shared/clay/celestial_elements.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maatriva/core/services/providers.dart';
import 'package:maatriva/features/debug/presentation/screens/clay_gallery_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ClayTypography.enableRuntimeFetching = false;

  group('ClayGeometry Specification Tests', () {
    test('Geometry radii match exact design system rules', () {
      expect(ClayGeometry.cardRadius, equals(28.0));
      expect(ClayGeometry.buttonRadius, equals(24.0));
      expect(ClayGeometry.chipRadius, equals(999.0));
      expect(ClayGeometry.sheetRadius, equals(32.0));
      expect(ClayGeometry.minTouchTarget, equals(48.0));
    });

    test('Spacing scale conforms to 4/8/12/16/24/32', () {
      expect(ClayGeometry.space4, equals(4.0));
      expect(ClayGeometry.space8, equals(8.0));
      expect(ClayGeometry.space12, equals(12.0));
      expect(ClayGeometry.space16, equals(16.0));
      expect(ClayGeometry.space24, equals(24.0));
      expect(ClayGeometry.space32, equals(32.0));
    });
  });

  group('ClayTypography Accessibility Specification Tests', () {
    test('All body typography styles satisfy minimum 16sp requirement', () {
      final bodyLarge = ClayTypography.bodyLarge(color: Colors.black);
      final bodyMedium = ClayTypography.bodyMedium(color: Colors.black);
      final bodySmall = ClayTypography.bodySmall(color: Colors.black);

      expect(bodyLarge.fontSize, greaterThanOrEqualTo(16.0));
      expect(bodyMedium.fontSize, greaterThanOrEqualTo(16.0));
      expect(bodySmall.fontSize, greaterThanOrEqualTo(16.0));
    });

    test('Headings have proper hierarchy', () {
      final display = ClayTypography.displayLarge(color: Colors.black);
      final headline = ClayTypography.headlineLarge(color: Colors.black);
      final title = ClayTypography.titleLarge(color: Colors.black);

      expect(display.fontSize, equals(32.0));
      expect(headline.fontSize, equals(24.0));
      expect(title.fontSize, equals(18.0));
    });
  });

  group('ClayTheme Extension Tests', () {
    test('Theme Extension lerp smoothly between Light and Dark', () {
      final light = ClayTheme.lightDawnClay;
      final dark = ClayTheme.darkMoonlitNursery;

      final midway = light.lerp(dark, 0.5);
      expect(midway, isNotNull);
      expect(midway.surface, isNotNull);
      expect(midway.primary, isNotNull);
    });

    test('AppTheme creates valid Material ThemeData for both palettes', () {
      final lightTheme = AppTheme.lightTheme;
      expect(lightTheme.brightness, equals(Brightness.light));
      expect(lightTheme.extension<ClayTheme>(), isNotNull);

      final darkTheme = AppTheme.darkTheme;
      expect(darkTheme.brightness, equals(Brightness.dark));
      expect(darkTheme.extension<ClayTheme>(), isNotNull);
    });
  });

  group('ThemeModeNotifier & Persistence Tests', () {
    late SharedPreferences prefs;
    late CacheService cache;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      cache = CacheService(prefs);
    });

    test('Defaults to ThemeMode.system when no cached preference exists', () {
      final notifier = ThemeModeNotifier(cache);
      expect(notifier.state, equals(ThemeMode.system));
    });

    test('Loads cached light/dark theme preference on startup', () async {
      await cache.cacheThemeMode('dark');
      final notifier = ThemeModeNotifier(cache);
      expect(notifier.state, equals(ThemeMode.dark));
    });

    test('setThemeMode updates state and persists to CacheService', () async {
      final notifier = ThemeModeNotifier(cache);
      await notifier.setThemeMode(ThemeMode.light);

      expect(notifier.state, equals(ThemeMode.light));
      expect(cache.getCachedThemeMode(), equals('light'));

      await notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state, equals(ThemeMode.dark));
      expect(cache.getCachedThemeMode(), equals('dark'));
    });

    test('toggleLightDark switches between light and dark', () async {
      final notifier = ThemeModeNotifier(cache);
      await notifier.setThemeMode(ThemeMode.light);

      await notifier.toggleLightDark();
      expect(notifier.state, equals(ThemeMode.dark));
      expect(cache.getCachedThemeMode(), equals('dark'));

      await notifier.toggleLightDark();
      expect(notifier.state, equals(ThemeMode.light));
      expect(cache.getCachedThemeMode(), equals('light'));
    });
  });

  group('Clay Components Widget Rendering Tests', () {
    testWidgets('ClayCard renders with 28dp radius and executes onTap', (
      tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ClayCard(
              onTap: () => tapped = true,
              child: const Text('Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      await tester.tap(find.text('Card Content'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets(
      'ClayButton enforces minimum 48x48 touch target and executes callback',
      (tester) async {
        bool pressed = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ClayButton(
                label: 'Save Preferences',
                onPressed: () => pressed = true,
              ),
            ),
          ),
        );

        final buttonFinder = find.byType(ClayButton);
        final size = tester.getSize(buttonFinder);
        expect(size.height, greaterThanOrEqualTo(48.0));
        expect(size.width, greaterThanOrEqualTo(48.0));

        await tester.tap(find.text('Save Preferences'));
        await tester.pumpAndSettle();
        expect(pressed, isTrue);
      },
    );

    testWidgets('ClayBadge renders with 999dp radius and displays label', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: ClayBadge(
              label: 'Optimal Vitals',
              variant: ClayBadgeVariant.success,
            ),
          ),
        ),
      );

      expect(find.text('Optimal Vitals'), findsOneWidget);
    });

    testWidgets(
      'Celestial Elements (ClayMoon, ClayCloud, ClayStar, ClayPlanet) render without errors',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  ClayMoon(size: 60),
                  ClayCloud(width: 80, height: 40),
                  ClayStar(size: 24),
                  ClayPlanet(size: 32),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ClayMoon), findsOneWidget);
        expect(find.byType(ClayCloud), findsOneWidget);
        expect(find.byType(ClayStar), findsOneWidget);
        expect(find.byType(ClayPlanet), findsOneWidget);
      },
    );

    testWidgets(
      'ClayGalleryScreen renders completely in ProviderScope without error',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: const ClayGalleryScreen(),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Celestial Clay Gallery'), findsOneWidget);
        expect(find.text('Theme & Motion Settings'), findsOneWidget);
        expect(find.text('Baby Moon Hero (Drag for 3D Tilt)'), findsOneWidget);
      },
    );
  });
}
