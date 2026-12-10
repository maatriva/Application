import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maatriva/core/theme/app_theme.dart';
import 'package:maatriva/core/theme/clay_typography.dart';
import 'package:maatriva/shared/widgets/clay/clay_card.dart';
import 'package:maatriva/shared/widgets/clay/clay_button.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    ClayTypography.enableRuntimeFetching = false;
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Clay Component Golden Tests (Light & Dark Mode)', () {
    testWidgets('ClayCard golden test in light mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: ClayCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'ClayCard Light Theme',
                      style: AppTheme.lightTheme.textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ClayCard),
        matchesGoldenFile('goldens/clay_card_light.png'),
      );
    });

    testWidgets('ClayCard golden test in dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: ClayCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'ClayCard Dark Theme',
                      style: AppTheme.darkTheme.textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ClayCard),
        matchesGoldenFile('goldens/clay_card_dark.png'),
      );
    });

    testWidgets('ClayButton golden test in light mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: ClayButton(
                text: 'Clay Button Light',
                variant: ClayButtonVariant.primary,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ClayButton),
        matchesGoldenFile('goldens/clay_button_light.png'),
      );
    });

    testWidgets('ClayButton golden test in dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: ClayButton(
                text: 'Clay Button Dark',
                variant: ClayButtonVariant.primary,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ClayButton),
        matchesGoldenFile('goldens/clay_button_dark.png'),
      );
    });
  });
}
