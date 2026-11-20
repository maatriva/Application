import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Maatriva'**
  String get appName;

  /// Tagline subtitle
  ///
  /// In en, this message translates to:
  /// **'Gentle Celestial Care for Your Little One'**
  String get tagline;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Maatriva'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A warm night-sky nursery sculpted from soft clay to keep your baby safe, comforted, and peacefully asleep.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingPairCradleTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair Your Smart Cradle'**
  String get onboardingPairCradleTitle;

  /// No description provided for @onboardingPairCradleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your Maatriva automated cradle to enable gentle rocking, nursery telemetry, and instant cries detection.'**
  String get onboardingPairCradleSubtitle;

  /// No description provided for @onboardingAddBabyTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet Your Little One'**
  String get onboardingAddBabyTitle;

  /// No description provided for @onboardingAddBabySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize gentle care, tailored sleep insights, and milestones for your baby.'**
  String get onboardingAddBabySubtitle;

  /// No description provided for @onboardingInviteFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Care with Family'**
  String get onboardingInviteFamilyTitle;

  /// No description provided for @onboardingInviteFamilySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite grandparents and trusted caretakers to watch over your baby with safe, time-limited access.'**
  String get onboardingInviteFamilySubtitle;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Why Maatriva Asks for Permissions'**
  String get permissionTitle;

  /// No description provided for @permissionNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Instant alerts wake you gently if your baby fusses, rolls over, or if the cradle requires attention.'**
  String get permissionNotificationDesc;

  /// No description provided for @permissionCameraDesc.
  ///
  /// In en, this message translates to:
  /// **'Allows live nursery video streaming so you can check on your sleeping baby anytime.'**
  String get permissionCameraDesc;

  /// No description provided for @permissionBluetoothDesc.
  ///
  /// In en, this message translates to:
  /// **'Quickly discovers and pairs your smart cradle device over low-energy connection.'**
  String get permissionBluetoothDesc;

  /// No description provided for @grantPermissions.
  ///
  /// In en, this message translates to:
  /// **'Allow Permissions'**
  String get grantPermissions;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// No description provided for @babyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Baby\'s Name'**
  String get babyNameLabel;

  /// No description provided for @babyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aarav or Ananya'**
  String get babyNameHint;

  /// No description provided for @babyDobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get babyDobLabel;

  /// No description provided for @babyDobHint.
  ///
  /// In en, this message translates to:
  /// **'Select baby\'s birthday'**
  String get babyDobHint;

  /// No description provided for @babyGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get babyGenderLabel;

  /// No description provided for @babyGenderGirl.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get babyGenderGirl;

  /// No description provided for @babyGenderBoy.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get babyGenderBoy;

  /// No description provided for @babyGenderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get babyGenderOther;

  /// No description provided for @babyWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth Weight (kg)'**
  String get babyWeightLabel;

  /// No description provided for @babyWeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3.2'**
  String get babyWeightHint;

  /// No description provided for @babyHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth Height (cm)'**
  String get babyHeightLabel;

  /// No description provided for @babyHeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 49'**
  String get babyHeightHint;

  /// No description provided for @babyBloodGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood Group (Optional)'**
  String get babyBloodGroupLabel;

  /// No description provided for @parentNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent\'s Name'**
  String get parentNameLabel;

  /// No description provided for @parentNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get parentNameHint;

  /// No description provided for @parentPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get parentPhoneLabel;

  /// No description provided for @parentPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get parentPhoneHint;

  /// No description provided for @relationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship to Baby'**
  String get relationshipLabel;

  /// No description provided for @relationshipMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationshipMother;

  /// No description provided for @relationshipFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationshipFather;

  /// No description provided for @relationshipGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get relationshipGuardian;

  /// No description provided for @relationshipCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get relationshipCaregiver;

  /// No description provided for @deviceKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Cradle Registration Key'**
  String get deviceKeyLabel;

  /// No description provided for @deviceKeyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. CRADLE-A1B2C3'**
  String get deviceKeyHint;

  /// No description provided for @deviceKeyHelper.
  ///
  /// In en, this message translates to:
  /// **'Printed on the bottom plate of your Maatriva cradle.'**
  String get deviceKeyHelper;

  /// No description provided for @pairCradleButton.
  ///
  /// In en, this message translates to:
  /// **'Pair Smart Cradle'**
  String get pairCradleButton;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back, Mother'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step into your peaceful nursery haven'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin Your Nursery Journey'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account for serene, AI-guided baby care'**
  String get registerSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'mother@maatriva.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get confirmPasswordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Nursery'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create Parent Account'**
  String get signUpButton;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already registered?'**
  String get alreadyHaveAccount;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send gentle reset instructions to your email'**
  String get resetPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @homeCalmGreeting.
  ///
  /// In en, this message translates to:
  /// **'Everything is peaceful tonight'**
  String get homeCalmGreeting;

  /// No description provided for @homeStatusSleeping.
  ///
  /// In en, this message translates to:
  /// **'{name} is sleeping peacefully'**
  String homeStatusSleeping(String name);

  /// No description provided for @homeStatusAwake.
  ///
  /// In en, this message translates to:
  /// **'{name} is awake and resting quietly'**
  String homeStatusAwake(String name);

  /// No description provided for @homeStatusFussing.
  ///
  /// In en, this message translates to:
  /// **'{name} is fussing gently — cradle is soothing'**
  String homeStatusFussing(String name);

  /// No description provided for @homeStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Cradle is offline — check power and Wi-Fi'**
  String get homeStatusOffline;

  /// No description provided for @actionViewCamera.
  ///
  /// In en, this message translates to:
  /// **'View Nursery'**
  String get actionViewCamera;

  /// No description provided for @actionSoothe.
  ///
  /// In en, this message translates to:
  /// **'Soothe Baby'**
  String get actionSoothe;

  /// No description provided for @actionCallDoctor.
  ///
  /// In en, this message translates to:
  /// **'Call Paediatrician'**
  String get actionCallDoctor;

  /// No description provided for @actionNightWatch.
  ///
  /// In en, this message translates to:
  /// **'Night Watch'**
  String get actionNightWatch;

  /// No description provided for @metricHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get metricHeartRate;

  /// No description provided for @metricBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get metricBreathing;

  /// No description provided for @metricRoomTemp.
  ///
  /// In en, this message translates to:
  /// **'Room Temp'**
  String get metricRoomTemp;

  /// No description provided for @metricHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get metricHumidity;

  /// No description provided for @metricMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get metricMovement;

  /// No description provided for @metricComfortScore.
  ///
  /// In en, this message translates to:
  /// **'Comfort Score'**
  String get metricComfortScore;

  /// No description provided for @nightWatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Night Watch Mode'**
  String get nightWatchTitle;

  /// No description provided for @nightWatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ultra-dim celestial display keeping watch while you rest'**
  String get nightWatchSubtitle;

  /// No description provided for @nightWatchExit.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to exit Night Watch'**
  String get nightWatchExit;

  /// No description provided for @nightWatchSunsetSuggestion.
  ///
  /// In en, this message translates to:
  /// **'The sun has set. Would you like to enter Night Watch mode?'**
  String get nightWatchSunsetSuggestion;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn On'**
  String get turnOn;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @severityInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get severityInfo;

  /// No description provided for @severityNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get severityNotice;

  /// No description provided for @severityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get severityUrgent;

  /// No description provided for @severityEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency Alert'**
  String get severityEmergency;

  /// No description provided for @emergencyCallPediatrician.
  ///
  /// In en, this message translates to:
  /// **'Call Paediatrician Now'**
  String get emergencyCallPediatrician;

  /// No description provided for @emergencyViewLiveVideo.
  ///
  /// In en, this message translates to:
  /// **'Open Live Nursery Stream'**
  String get emergencyViewLiveVideo;

  /// No description provided for @emergencyDismiss.
  ///
  /// In en, this message translates to:
  /// **'I am with the baby'**
  String get emergencyDismiss;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Maatriva AI reports are informational summaries and never substitute professional medical advice. Always contact your pediatrician or emergency services if you are concerned.'**
  String get aiDisclaimer;

  /// No description provided for @cradleOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Cradle Disconnected'**
  String get cradleOfflineTitle;

  /// No description provided for @cradleOfflineInstructions.
  ///
  /// In en, this message translates to:
  /// **'We cannot receive nursery telemetry. Please ensure the cradle power cable is securely connected and your home Wi-Fi is active.'**
  String get cradleOfflineInstructions;

  /// No description provided for @themeDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn Clay (Light)'**
  String get themeDawn;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight Clay (Dark)'**
  String get themeMidnight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get themeSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी (Hindi)'**
  String get languageHindi;

  /// No description provided for @reduceMotionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reduce Celestial Animations'**
  String get reduceMotionLabel;

  /// No description provided for @reduceMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Calms floating motions and particle effects for gentle comfort'**
  String get reduceMotionSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
