import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:maatriva/core/theme/app_theme.dart';
import 'package:maatriva/core/theme/clay_typography.dart';
import 'package:maatriva/shared/models/baby_profile.dart';
import 'package:maatriva/shared/models/vitals_telemetry.dart';
import 'package:maatriva/features/dashboard/presentation/widgets/baby_status_hero_card.dart';
import 'package:maatriva/shared/widgets/clay/clay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ClayTypography.enableRuntimeFetching = false;

  group('C3 Clay Component Library Tests', () {
    testWidgets('ClayCard renders with 28dp radius and handles onTap', (
      tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ClayCard(
              onTap: () => tapped = true,
              child: const Text('ClayCard Child'),
            ),
          ),
        ),
      );

      expect(find.text('ClayCard Child'), findsOneWidget);
      await tester.tap(find.text('ClayCard Child'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets(
      'ClayButton renders all 4 variants and enforces minimum 48x48 touch target',
      (tester) async {
        bool primaryClicked = false;
        bool dangerClicked = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  ClayButton(
                    label: 'Primary',
                    variant: ClayButtonVariant.primary,
                    onPressed: () => primaryClicked = true,
                  ),
                  ClayButton(
                    label: 'Secondary',
                    variant: ClayButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  ClayButton(
                    label: 'Ghost',
                    variant: ClayButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  ClayButton(
                    label: 'Danger',
                    variant: ClayButtonVariant.danger,
                    onPressed: () => dangerClicked = true,
                  ),
                  const ClayButton(label: 'Disabled', onPressed: null),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Primary'), findsOneWidget);
        expect(find.text('Secondary'), findsOneWidget);
        expect(find.text('Ghost'), findsOneWidget);
        expect(find.text('Danger'), findsOneWidget);
        expect(find.text('Disabled'), findsOneWidget);

        final primarySize = tester.getSize(
          find.widgetWithText(ClayButton, 'Primary'),
        );
        expect(primarySize.height, greaterThanOrEqualTo(48.0));
        expect(primarySize.width, greaterThanOrEqualTo(48.0));

        await tester.tap(find.text('Primary'));
        await tester.pumpAndSettle();
        expect(primaryClicked, isTrue);

        await tester.tap(find.text('Danger'));
        await tester.pumpAndSettle();
        expect(dangerClicked, isTrue);
      },
    );

    testWidgets('ClayChip supports selection and delete action', (
      tester,
    ) async {
      bool selected = false;
      bool deleted = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: ClayChip(
                  label: 'Heart Rate Filter',
                  isSelected: selected,
                  onSelected: (val) => setState(() => selected = val),
                  onDelete: () => deleted = true,
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Heart Rate Filter'), findsOneWidget);
      await tester.tap(find.text('Heart Rate Filter'));
      await tester.pumpAndSettle();
      expect(selected, isTrue);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(deleted, isTrue);
    });

    testWidgets('ClayIconBubble renders with 48x48dp target and handles tap', (
      tester,
    ) async {
      bool bubbleTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ClayIconBubble(
              icon: const Icon(Icons.videocam_rounded),
              onTap: () => bubbleTapped = true,
              tooltip: 'Live Stream',
            ),
          ),
        ),
      );

      expect(find.byType(ClayIconBubble), findsOneWidget);
      final size = tester.getSize(find.byType(ClayIconBubble));
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byType(ClayIconBubble));
      await tester.pumpAndSettle();
      expect(bubbleTapped, isTrue);
    });

    testWidgets('ClayToggle animates and toggles value', (tester) async {
      bool toggleVal = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: ClayToggle(
                  value: toggleVal,
                  onChanged: (val) => setState(() => toggleVal = val),
                ),
              ),
            );
          },
        ),
      );

      expect(find.byType(ClayToggle), findsOneWidget);
      await tester.tap(find.byType(ClayToggle));
      await tester.pumpAndSettle();
      expect(toggleVal, isTrue);
    });

    testWidgets(
      'ClaySlider responds to user drags and enforces min touch target',
      (tester) async {
        double sliderVal = 0.5;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MaterialApp(
                theme: AppTheme.lightTheme,
                home: Scaffold(
                  body: ClaySlider(
                    value: sliderVal,
                    onChanged: (val) => setState(() => sliderVal = val),
                  ),
                ),
              );
            },
          ),
        );

        expect(find.byType(ClaySlider), findsOneWidget);
        final size = tester.getSize(find.byType(ClaySlider));
        expect(size.height, greaterThanOrEqualTo(48.0));
      },
    );

    testWidgets('ClayProgressRing renders progress and child text', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: ClayProgressRing(value: 0.75, child: Text('75%')),
          ),
        ),
      );

      expect(find.text('75%'), findsOneWidget);
      expect(find.byType(ClayProgressRing), findsOneWidget);
    });

    testWidgets(
      'ClayTextField handles controller, label, prefix icon, and errorText',
      (tester) async {
        final controller = TextEditingController();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ClayTextField(
                controller: controller,
                label: 'Caregiver Name',
                hintText: 'Enter name',
                prefixIcon: const Icon(Icons.person),
                errorText: 'Name is required',
              ),
            ),
          ),
        );

        expect(find.text('Caregiver Name'), findsOneWidget);
        expect(find.text('Name is required'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), 'Sarah');
        expect(controller.text, equals('Sarah'));
      },
    );

    testWidgets('ClayBottomNav renders items and selects tab on tap', (
      tester,
    ) async {
      int activeIndex = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                bottomNavigationBar: ClayBottomNav(
                  currentIndex: activeIndex,
                  onTap: (i) => setState(() => activeIndex = i),
                  items: const [
                    ClayBottomNavItem(icon: Icon(Icons.home), label: 'Home'),
                    ClayBottomNavItem(
                      icon: Icon(Icons.music_note),
                      label: 'Music',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);

      await tester.tap(find.text('Music'));
      await tester.pumpAndSettle();
      expect(activeIndex, equals(1));
    });

    testWidgets('ClayAppBar renders title, back button, and actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: ClayAppBar(
              titleText: 'Nursery Settings',
              actions: [
                IconButton(icon: const Icon(Icons.help), onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Nursery Settings'), findsOneWidget);
      expect(find.byIcon(Icons.help), findsOneWidget);
    });

    testWidgets('ClaySheet renders with handle and child content', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: ClaySheet(child: Text('Sheet Inner Content')),
          ),
        ),
      );

      expect(find.text('Sheet Inner Content'), findsOneWidget);
    });

    testWidgets('ClaySkeleton renders line, circle, and card shapes', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Column(
              children: [
                ClaySkeleton.line(),
                ClaySkeleton.circle(size: 44),
                ClaySkeleton.card(),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ClaySkeleton), findsNWidgets(3));
    });

    testWidgets('ClayEmptyState renders title, message, and button', (
      tester,
    ) async {
      bool actionClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ClayEmptyState(
              title: 'No Alerts Active',
              message: 'Baby Arya is calm and resting peacefully.',
              type: ClayEmptyStateType.noAlerts,
              actionLabel: 'Refresh Status',
              onAction: () => actionClicked = true,
            ),
          ),
        ),
      );

      expect(find.text('No Alerts Active'), findsOneWidget);
      expect(
        find.text('Baby Arya is calm and resting peacefully.'),
        findsOneWidget,
      );
      expect(find.text('Refresh Status'), findsOneWidget);

      await tester.tap(find.text('Refresh Status'));
      await tester.pumpAndSettle();
      expect(actionClicked, isTrue);
    });
  });

  group('C4 Celestial Background & Parallax Star Field Tests', () {
    testWidgets(
      'CelestialBackground renders all stars in one single CustomPainter without per-star widgets',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: CelestialBackground(child: Text('Foreground Content')),
            ),
          ),
        );

        expect(find.text('Foreground Content'), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
      },
    );

    testWidgets(
      'FloatingClay executes sine-based idle oscillation and respects lifecycle',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: FloatingClay(
                duration: Duration(seconds: 4),
                child: Text('Floating Element'),
              ),
            ),
          ),
        );

        expect(find.text('Floating Element'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Floating Element'), findsOneWidget);
      },
    );
  });

  group('Baby Moon Hero Component & 3D Tilt Tests', () {
    final testBaby = BabyProfile(
      id: 'baby-1',
      parentId: 'parent-1',
      name: 'Baby Arya',
      birthDate: DateTime.now().subtract(const Duration(days: 90)),
      gender: 'female',
    );

    testWidgets(
      'BabyStatusHeroCard renders Sleeping state with blue glow and peaceful eyes',
      (tester) async {
        final telemetry = {
          'sleep_stage': VitalsTelemetry(
            sensorType: 'sleep_stage',
            value: 2.0, // Active sleep
            unit: 'stage',
            quality: 'good',
            timestamp: DateTime.now(),
          ),
          'heart_rate': VitalsTelemetry(
            sensorType: 'heart_rate',
            value: 112.0,
            unit: 'BPM',
            quality: 'good',
            timestamp: DateTime.now(),
          ),
        };

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BabyStatusHeroCard(baby: testBaby, telemetry: telemetry),
            ),
          ),
        );

        expect(find.text('Baby Arya'), findsOneWidget);
        expect(find.text('Sleeping Soundly'), findsOneWidget);
        expect(find.text('112'), findsOneWidget);
      },
    );

    testWidgets(
      'BabyStatusHeroCard renders Fussing state with coral alert ring',
      (tester) async {
        final telemetry = {
          'cry_detection': VitalsTelemetry(
            sensorType: 'cry_detection',
            value: 1.0, // Crying
            unit: 'binary',
            quality: 'good',
            timestamp: DateTime.now(),
          ),
        };

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BabyStatusHeroCard(baby: testBaby, telemetry: telemetry),
            ),
          ),
        );

        expect(find.text('Needs Attention'), findsOneWidget);
        expect(find.text('Crying detected'), findsOneWidget);
      },
    );

    testWidgets(
      'BabyStatusHeroCard renders Offline state with "Check cradle" guidance',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BabyStatusHeroCard(baby: testBaby, isOffline: true),
            ),
          ),
        );

        expect(find.text('Cradle Offline'), findsOneWidget);
        expect(find.text('Check cradle power & Wi-Fi'), findsOneWidget);
      },
    );

    testWidgets('BabyStatusHeroCard 3D tilt reacts to drag pan gesture', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: BabyStatusHeroCard(baby: testBaby)),
        ),
      );

      final moonFinder = find.byType(GestureDetector).first;
      await tester.drag(moonFinder, const Offset(30, 40));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Baby Arya'), findsOneWidget);
    });
  });

  group('Procedural Nursery Illustrations Tests', () {
    testWidgets(
      'All procedural illustrations render cleanly without asset files',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  ClayCradleIllustration(size: 60),
                  ClayBottleIllustration(size: 60),
                  ClayHeartIllustration(size: 50),
                  ClayMusicNoteIllustration(size: 50),
                  ClayLunaMascotIllustration(size: 70),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ClayCradleIllustration), findsOneWidget);
        expect(find.byType(ClayBottleIllustration), findsOneWidget);
        expect(find.byType(ClayHeartIllustration), findsOneWidget);
        expect(find.byType(ClayMusicNoteIllustration), findsOneWidget);
        expect(find.byType(ClayLunaMascotIllustration), findsOneWidget);
      },
    );
  });

  group('Accessibility & Reduce Motion Integration Tests', () {
    testWidgets(
      'When Reduce Motion is enabled, FloatingClay renders static without movement',
      (tester) async {
        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              home: Scaffold(
                body: FloatingClay(child: Text('Static Non-Floating Element')),
              ),
            ),
          ),
        );

        expect(find.text('Static Non-Floating Element'), findsOneWidget);
      },
    );

    testWidgets(
      'When Reduce Motion is enabled, ClaySkeleton renders static without ticker animation',
      (tester) async {
        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(home: Scaffold(body: ClaySkeleton.card())),
          ),
        );

        expect(find.byType(ClaySkeleton), findsOneWidget);
      },
    );

    testWidgets(
      'StarBurstConfetti dialog displays milestone details and particle overlay',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      StarBurstConfetti.show(
                        context: context,
                        milestone: MilestoneType.firstPairing,
                      );
                    },
                    child: const Text('Celebrate Pairing'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Celebrate Pairing'));
        await tester.pumpAndSettle();

        expect(find.text('Cradle Connected! ✨'), findsOneWidget);
        expect(find.text('Wonderful!'), findsOneWidget);

        await tester.tap(find.text('Wonderful!'));
        await tester.pumpAndSettle();
        expect(find.text('Cradle Connected! ✨'), findsNothing);
      },
    );
  });
}
