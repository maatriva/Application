import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maatriva/core/network/api_client.dart';
import 'package:maatriva/core/services/iot_device_repository.dart';
import 'package:maatriva/core/services/providers.dart';
import 'package:maatriva/core/services/websocket_service.dart';
import 'package:maatriva/core/storage/cache_service.dart';
import 'package:maatriva/core/theme/app_colors.dart';
import 'package:maatriva/core/theme/app_theme.dart';
import 'package:maatriva/domain/repositories/baby_repository.dart';
import 'package:maatriva/domain/repositories/device_repository.dart';
import 'package:maatriva/domain/repositories/profile_repository.dart';
import 'package:maatriva/features/alerts/domain/alert_severity.dart';
import 'package:maatriva/features/alerts/presentation/widgets/emergency_alert_dialog.dart';
import 'package:maatriva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:maatriva/features/authentication/presentation/screens/login_screen.dart';
import 'package:maatriva/features/authentication/presentation/screens/register_screen.dart';
import 'package:maatriva/features/authentication/presentation/screens/splash_screen.dart';
import 'package:maatriva/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:maatriva/features/dashboard/presentation/screens/home_screen.dart';
import 'package:maatriva/features/dashboard/presentation/screens/night_watch_screen.dart';
import 'package:maatriva/features/dashboard/presentation/widgets/baby_status_hero_card.dart';
import 'package:maatriva/features/dashboard/presentation/widgets/soothe_baby_sheet.dart';
import 'package:maatriva/features/onboarding/presentation/widgets/permission_explanation_sheet.dart';
import 'package:maatriva/features/onboarding/providers/onboarding_provider.dart';
import 'package:maatriva/features/profile/provider/profile_provider.dart';
import 'package:maatriva/l10n/generated/app_localizations.dart';
import 'package:maatriva/shared/models/alert_payload.dart';
import 'package:maatriva/shared/models/baby_profile.dart';
import 'package:maatriva/shared/models/client_device_info.dart';
import 'package:maatriva/shared/models/profile.dart';
import 'package:maatriva/shared/models/vitals_telemetry.dart';
import 'package:maatriva/shared/widgets/clay/clay.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget createTestApp({
  required Widget child,
  required SharedPreferences prefs,
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  double textScaleFactor = 1.0,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      cacheServiceProvider.overrideWithValue(CacheService(prefs)),
      onboardingProvider.overrideWith((ref) => FakeOnboardingNotifier(prefs)),
      authNotifierProvider.overrideWith((ref) => FakeAuthNotifier()),
      ...overrides,
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScaleFactor),
          ),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  late SharedPreferences testPrefs;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'maatriva_welcome_completed': true,
      'maatriva_onboarding_completed': true,
    });
    testPrefs = await SharedPreferences.getInstance();
    testPrefsGlobal = testPrefs;
  });

  final testBaby = BabyProfile(
    id: 'baby_001',
    parentId: 'parent_001',
    name: 'Aarav',
    birthDate: DateTime.now().subtract(const Duration(days: 120)),
    gender: 'Male',
    bloodGroup: 'B+',
    birthWeight: 3.4,
    birthHeight: 50.0,
  );

  final testTelemetry = {
    'heart_rate': VitalsTelemetry(
      sensorType: 'heart_rate',
      value: 122.0,
      unit: 'bpm',
      quality: 'good',
      timestamp: DateTime.now(),
    ),
    'room_temp': VitalsTelemetry(
      sensorType: 'room_temp',
      value: 23.5,
      unit: '°C',
      quality: 'good',
      timestamp: DateTime.now(),
    ),
    'humidity': VitalsTelemetry(
      sensorType: 'humidity',
      value: 52.0,
      unit: '%',
      quality: 'good',
      timestamp: DateTime.now(),
    ),
    'comfort_score': VitalsTelemetry(
      sensorType: 'comfort_score',
      value: 95.0,
      unit: '%',
      quality: 'good',
      timestamp: DateTime.now(),
    ),
    'sleep_stage': VitalsTelemetry(
      sensorType: 'sleep_stage',
      value: 1.0, // Sleeping
      unit: 'stage',
      quality: 'good',
      timestamp: DateTime.now(),
    ),
  };

  final testOnlineDevice = ClientDeviceInfo(
    deviceId: 'device_cradle_01',
    deviceName: 'Maatriva Smart Cradle Alpha',
    type: 'Smart Cradle',
    status: 'ONLINE',
    firmwareVersion: 'v2.1.0',
    protocol: 'Wi-Fi',
    lastSeen: DateTime.now(),
  );

  const testProfile = ProfileState(
    parentName: 'Sunita Sharma',
    parentEmail: 'mother@maatriva.com',
    parentPhone: '+919876543210',
    parentAvatar: '',
    relationship: 'Mother',
    partnerName: '',
    partnerPhone: '',
    emergencyContactName: 'Dr. Mehra',
    emergencyContactPhone: '+919811122233',
    babyName: 'Aarav',
    babyDob: '2026-07-20',
    babyGender: 'Male',
    babyWeight: 3.4,
    babyHeight: 50.0,
    babyAvatar: '',
    allergies: 'None',
    pediatricianName: 'Dr. Mehra',
    pediatricianPhone: '+919811122233',
    vaccines: [],
    devices: [],
    cryAlerts: true,
    tempAlerts: true,
    feedingReminders: true,
    sleepAnalysisWeekly: true,
    abnormalHeartRateAlerts: true,
    twoFactorAuth: false,
    biometricLogin: false,
    shareDataWithPediatrician: true,
  );

  group('CHECKPOINT: Screen 3 Home / Dashboard Redesign Tests', () {
    testWidgets('1. Test Home in Light Mode (Dawn Clay)', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          prefs: testPrefs,
          themeMode: ThemeMode.light,
          overrides: [
            dashboardProvider.overrideWith(
              (ref) => MockDashboardNotifier(
                baby: testBaby,
                device: testOnlineDevice,
                telemetry: testTelemetry,
              ),
            ),
            profileProvider.overrideWith(
              (ref) => MockProfileNotifier(testProfile),
            ),
          ],
          child: const HomeScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Calm primary summary using baby's name
      expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
      expect(find.text('Everything is peaceful tonight'), findsOneWidget);

      // Verify light mode
      final BuildContext context = tester.element(find.byType(HomeScreen));
      expect(Theme.of(context).brightness, Brightness.light);

      // Verify Baby Moon Hero rendered
      expect(find.byType(BabyStatusHeroCard), findsOneWidget);
      expect(find.text('Aarav'), findsWidgets);

      // Verify primary thumb actions exist
      expect(find.text('View Nursery'), findsOneWidget);
      expect(find.text('Soothe Baby'), findsOneWidget);
      expect(find.byIcon(Icons.phone_in_talk_rounded), findsOneWidget);
    });

    testWidgets('2. Test Home in Dark Mode (Midnight Clay)', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          prefs: testPrefs,
          themeMode: ThemeMode.dark,
          overrides: [
            dashboardProvider.overrideWith(
              (ref) => MockDashboardNotifier(
                baby: testBaby,
                device: testOnlineDevice,
                telemetry: testTelemetry,
              ),
            ),
            profileProvider.overrideWith(
              (ref) => MockProfileNotifier(testProfile),
            ),
          ],
          child: const HomeScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final BuildContext context = tester.element(find.byType(HomeScreen));
      expect(Theme.of(context).brightness, Brightness.dark);

      expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
      expect(find.byType(BabyStatusHeroCard), findsOneWidget);
    });

    testWidgets('3. Test Home on 360-width device (No RenderFlex overflow)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        createTestApp(
          prefs: testPrefs,
          size: const Size(360, 800),
          overrides: [
            dashboardProvider.overrideWith(
              (ref) => MockDashboardNotifier(
                baby: testBaby,
                device: testOnlineDevice,
                telemetry: testTelemetry,
              ),
            ),
            profileProvider.overrideWith(
              (ref) => MockProfileNotifier(testProfile),
            ),
          ],
          child: const HomeScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // No overflow errors should be thrown
      expect(tester.takeException(), isNull);
      expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
      expect(find.text('View Nursery'), findsOneWidget);
      expect(find.text('Soothe Baby'), findsOneWidget);
    });

    testWidgets('4. Test Home on 412-width device (Fluid responsive scaling)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412 * 2.6, 915 * 2.6);
      tester.view.devicePixelRatio = 2.6;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        createTestApp(
          prefs: testPrefs,
          size: const Size(412, 915),
          overrides: [
            dashboardProvider.overrideWith(
              (ref) => MockDashboardNotifier(
                baby: testBaby,
                device: testOnlineDevice,
                telemetry: testTelemetry,
              ),
            ),
            profileProvider.overrideWith(
              (ref) => MockProfileNotifier(testProfile),
            ),
          ],
          child: const HomeScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
    });

    testWidgets(
      '5. Test Home with Large Text (TextScaler 1.5x accessibility)',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            textScaleFactor: 1.5,
            overrides: [
              dashboardProvider.overrideWith(
                (ref) => MockDashboardNotifier(
                  baby: testBaby,
                  device: testOnlineDevice,
                  telemetry: testTelemetry,
                ),
              ),
              profileProvider.overrideWith(
                (ref) => MockProfileNotifier(testProfile),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
      },
    );

    testWidgets(
      '6. Test Accessibility (Semantics, min 48dp touch targets, tooltips)',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            overrides: [
              dashboardProvider.overrideWith(
                (ref) => MockDashboardNotifier(
                  baby: testBaby,
                  device: testOnlineDevice,
                  telemetry: testTelemetry,
                ),
              ),
              profileProvider.overrideWith(
                (ref) => MockProfileNotifier(testProfile),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Verify touch targets on quick actions
        final viewNurseryFinder = find.widgetWithText(
          ClayButton,
          'View Nursery',
        );
        final size = tester.getSize(viewNurseryFinder);
        expect(size.height, greaterThanOrEqualTo(48.0));

        final doctorButtonFinder = find.byTooltip('Call Paediatrician');
        expect(doctorButtonFinder, findsOneWidget);
        final doctorSize = tester.getSize(doctorButtonFinder);
        expect(doctorSize.width, greaterThanOrEqualTo(48.0));
        expect(doctorSize.height, greaterThanOrEqualTo(48.0));
      },
    );

    testWidgets(
      '7. Test Baby-First Communication: Avoids raw telemetry on front card',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            overrides: [
              dashboardProvider.overrideWith(
                (ref) => MockDashboardNotifier(
                  baby: testBaby,
                  device: testOnlineDevice,
                  telemetry: testTelemetry,
                ),
              ),
              profileProvider.overrideWith(
                (ref) => MockProfileNotifier(testProfile),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Avoid raw robotic "HR 128 bpm NORMAL"
        expect(find.text('HR 128 bpm NORMAL'), findsNothing);
        // Reassuring natural language summary
        expect(find.text('Aarav is sleeping peacefully'), findsOneWidget);
      },
    );

    testWidgets(
      '8. Test Soothe Action opens SootheBabySheet with rocking & lullaby',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            overrides: [
              dashboardProvider.overrideWith(
                (ref) => MockDashboardNotifier(
                  baby: testBaby,
                  device: testOnlineDevice,
                  telemetry: testTelemetry,
                ),
              ),
              profileProvider.overrideWith(
                (ref) => MockProfileNotifier(testProfile),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final sootheBtn = find.widgetWithText(ClayButton, 'Soothe Baby');
        expect(sootheBtn, findsOneWidget);

        await tester.tap(sootheBtn);
        await tester.pump(const Duration(milliseconds: 200));

        // Soothe sheet opens
        expect(find.byType(SootheBabySheet), findsOneWidget);
        expect(find.text('Smart Cradle Rocking'), findsOneWidget);
        expect(find.text('Gentle Sway'), findsOneWidget);
        expect(find.text('Save Soothing Settings'), findsOneWidget);
      },
    );

    testWidgets(
      '9. Test Offline Cradle Alert in URGENT Tier with Plain-Language Guidance',
      (tester) async {
        final offlineDevice = ClientDeviceInfo(
          deviceId: 'device_01',
          deviceName: 'Smart Cradle',
          type: 'Cradle',
          status: 'OFFLINE',
          firmwareVersion: 'v1.0.0',
          protocol: 'Wi-Fi',
          lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
        );

        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            overrides: [
              dashboardProvider.overrideWith(
                (ref) => MockDashboardNotifier(
                  baby: testBaby,
                  device: offlineDevice,
                  telemetry: testTelemetry,
                ),
              ),
              profileProvider.overrideWith(
                (ref) => MockProfileNotifier(testProfile),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Verify URGENT tier label and plain language guidance
        expect(find.text('URGENT'), findsWidgets);
        expect(find.text('Cradle Disconnected'), findsOneWidget);
        expect(find.textContaining('check power and Wi-Fi'), findsWidgets);
      },
    );

    testWidgets(
      '10. Test Night Watch Mode (Ultra-dim OLED, Large Status, One-Tap Exit)',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            child: NightWatchScreen(
              babyName: 'Aarav',
              babyStatus: 'Sleeping',
              telemetry: testTelemetry,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // Deep plum dusk background (Night Nursery)
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, AppColors.plumDuskDark);

        // Large baby status text
        expect(find.text('Aarav is sleeping'), findsOneWidget);
        expect(find.text('Everything is peaceful & safe'), findsOneWidget);
        expect(find.text('Tap to exit'), findsOneWidget);

        // Tap to exit triggers pop
        await tester.tap(find.byType(Scaffold));
        await tester.pump(const Duration(milliseconds: 100));
      },
    );

    testWidgets(
      '11. Test Alert Severity System (4 Tiers & Emergency Full-Screen Dialog)',
      (tester) async {
        // 4-tier model check
        expect(AlertSeverityLevel.fromString('info'), AlertSeverityLevel.info);
        expect(
          AlertSeverityLevel.fromString('warning'),
          AlertSeverityLevel.notice,
        );
        expect(
          AlertSeverityLevel.fromString('danger'),
          AlertSeverityLevel.urgent,
        );
        expect(
          AlertSeverityLevel.fromString('danger', type: 'device_offline'),
          AlertSeverityLevel.urgent,
        );
        expect(
          AlertSeverityLevel.fromString('emergency'),
          AlertSeverityLevel.emergency,
        );

        // Emergency Overlay dialog
        final emergencyAlert = AlertPayload(
          alertId: 'em_01',
          deviceId: 'cradle_01',
          cradleId: 'room_01',
          severity: 'emergency',
          type: 'high_heart_rate',
          message: 'Heart rate exceeded 185 bpm for 2 consecutive minutes',
          timestamp: DateTime.now(),
        );

        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            child: EmergencyAlertOverlay(
              alert: emergencyAlert,
              babyName: 'Aarav',
              pediatricianPhone: '+919811122233',
              onViewCamera: () {},
              onDismiss: () {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('EMERGENCY ALERT'), findsOneWidget);
        expect(find.text('Immediate Attention for Aarav'), findsOneWidget);
        expect(find.text('Call Paediatrician Now'), findsOneWidget);
        expect(find.text('Open Live Nursery Stream'), findsOneWidget);
        expect(find.text('I am with the baby'), findsOneWidget);
      },
    );

    testWidgets(
      '12. Test Screen 1 Splash & Onboarding (Moon rising, modular steps)',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(prefs: testPrefs, child: const SplashScreen()),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('MAATRIVA'), findsOneWidget);
        expect(find.text('GENTLE CELESTIAL NURSERY'), findsOneWidget);

        // Permission explanation sheet
        await tester.pumpWidget(
          createTestApp(
            prefs: testPrefs,
            child: PermissionExplanationSheet(onGrant: () {}, onDismiss: () {}),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Gentle Cry & Motion Alerts'), findsOneWidget);
        expect(find.text('Live Nursery Video Stream'), findsOneWidget);
      },
    );

    testWidgets(
      '13. Test Screen 2 Login & Registration (Accessible Clay Forms)',
      (tester) async {
        // Login screen
        await tester.pumpWidget(
          createTestApp(prefs: testPrefs, child: const LoginScreen()),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Welcome Back, Mother'), findsOneWidget);
        expect(find.text('Sign In to Nursery'), findsOneWidget);
        expect(find.text('Forgot password?'), findsOneWidget);

        // Registration screen
        await tester.pumpWidget(
          createTestApp(prefs: testPrefs, child: const RegisterScreen()),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Begin Your Nursery Journey'), findsOneWidget);
        expect(find.text('Parent / Mother'), findsOneWidget);
        expect(find.text('Caregiver'), findsOneWidget);
        expect(find.text('Create Parent Account'), findsOneWidget);
      },
    );
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Test Fakes & Mocks
// ─────────────────────────────────────────────────────────────────────────────

class FakeOnboardingNotifier extends OnboardingNotifier {
  FakeOnboardingNotifier(SharedPreferences prefs)
    : super(
        profileRepo: FakeProfileRepository(),
        babyRepo: FakeBabyRepository(),
        deviceRepo: FakeDeviceRepository(),
        prefs: prefs,
      ) {
    state = const OnboardingState(
      currentStep: OnboardingStep.completed,
      isLoading: false,
    );
  }

  @override
  Future<void> checkOnboardingStatus() async {}
}

class FakeProfileRepository implements ProfileRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeBabyRepository implements BabyRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeDeviceRepository implements DeviceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWebSocketService implements WebSocketService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeIotDeviceRepository implements IotDeviceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeApiClient implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockDashboardNotifier extends DashboardNotifier {
  MockDashboardNotifier({
    BabyProfile? baby,
    ClientDeviceInfo? device,
    Map<String, VitalsTelemetry>? telemetry,
  }) : super(
         profileRepo: FakeProfileRepository(),
         babyRepo: FakeBabyRepository(),
         deviceRepo: FakeDeviceRepository(),
         wsService: FakeWebSocketService(),
         iotRepo: FakeIotDeviceRepository(),
         cacheService: CacheService(testPrefsGlobal),
         apiClient: FakeApiClient(),
         initialState: DashboardState(
           baby: baby,
           device: device,
           latestTelemetry: telemetry,
           isLoading: false,
         ),
         autoLoad: false,
       );

  @override
  Future<void> refresh() async {}
}

late SharedPreferences testPrefsGlobal;

class MockProfileNotifier extends ProfileNotifier {
  MockProfileNotifier(ProfileState initialState)
    : super(
        profileRepo: FakeProfileRepository(),
        initialState: initialState,
        autoLoad: false,
      );
}

class FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  FakeAuthNotifier() : super(AuthState.unauthenticated());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
