// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Maatriva';

  @override
  String get tagline => 'Gentle Celestial Care for Your Little One';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get continueButton => 'Continue';

  @override
  String get finish => 'Finish';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get done => 'Done';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Maatriva';

  @override
  String get onboardingWelcomeSubtitle =>
      'A warm night-sky nursery sculpted from soft clay to keep your baby safe, comforted, and peacefully asleep.';

  @override
  String get onboardingPairCradleTitle => 'Pair Your Smart Cradle';

  @override
  String get onboardingPairCradleSubtitle =>
      'Connect your Maatriva automated cradle to enable gentle rocking, nursery telemetry, and instant cries detection.';

  @override
  String get onboardingAddBabyTitle => 'Meet Your Little One';

  @override
  String get onboardingAddBabySubtitle =>
      'Personalize gentle care, tailored sleep insights, and milestones for your baby.';

  @override
  String get onboardingInviteFamilyTitle => 'Share Care with Family';

  @override
  String get onboardingInviteFamilySubtitle =>
      'Invite grandparents and trusted caretakers to watch over your baby with safe, time-limited access.';

  @override
  String get permissionTitle => 'Why Maatriva Asks for Permissions';

  @override
  String get permissionNotificationDesc =>
      'Instant alerts wake you gently if your baby fusses, rolls over, or if the cradle requires attention.';

  @override
  String get permissionCameraDesc =>
      'Allows live nursery video streaming so you can check on your sleeping baby anytime.';

  @override
  String get permissionBluetoothDesc =>
      'Quickly discovers and pairs your smart cradle device over low-energy connection.';

  @override
  String get grantPermissions => 'Allow Permissions';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String get babyNameLabel => 'Baby\'s Name';

  @override
  String get babyNameHint => 'e.g. Aarav or Ananya';

  @override
  String get babyDobLabel => 'Date of Birth';

  @override
  String get babyDobHint => 'Select baby\'s birthday';

  @override
  String get babyGenderLabel => 'Gender';

  @override
  String get babyGenderGirl => 'Girl';

  @override
  String get babyGenderBoy => 'Boy';

  @override
  String get babyGenderOther => 'Other';

  @override
  String get babyWeightLabel => 'Birth Weight (kg)';

  @override
  String get babyWeightHint => 'e.g. 3.2';

  @override
  String get babyHeightLabel => 'Birth Height (cm)';

  @override
  String get babyHeightHint => 'e.g. 49';

  @override
  String get babyBloodGroupLabel => 'Blood Group (Optional)';

  @override
  String get parentNameLabel => 'Parent\'s Name';

  @override
  String get parentNameHint => 'Your full name';

  @override
  String get parentPhoneLabel => 'Phone Number';

  @override
  String get parentPhoneHint => '+91 98765 43210';

  @override
  String get relationshipLabel => 'Relationship to Baby';

  @override
  String get relationshipMother => 'Mother';

  @override
  String get relationshipFather => 'Father';

  @override
  String get relationshipGuardian => 'Guardian';

  @override
  String get relationshipCaregiver => 'Caregiver';

  @override
  String get deviceKeyLabel => 'Cradle Registration Key';

  @override
  String get deviceKeyHint => 'e.g. CRADLE-A1B2C3';

  @override
  String get deviceKeyHelper =>
      'Printed on the bottom plate of your Maatriva cradle.';

  @override
  String get pairCradleButton => 'Pair Smart Cradle';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get loginTitle => 'Welcome Back, Mother';

  @override
  String get loginSubtitle => 'Step into your peaceful nursery haven';

  @override
  String get registerTitle => 'Begin Your Nursery Journey';

  @override
  String get registerSubtitle =>
      'Create an account for serene, AI-guided baby care';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get emailHint => 'mother@maatriva.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Repeat your password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signInButton => 'Sign In to Nursery';

  @override
  String get signUpButton => 'Create Parent Account';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already registered?';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get resetPasswordSubtitle =>
      'We will send gentle reset instructions to your email';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get homeCalmGreeting => 'Everything is peaceful tonight';

  @override
  String homeStatusSleeping(String name) {
    return '$name is sleeping peacefully';
  }

  @override
  String homeStatusAwake(String name) {
    return '$name is awake and resting quietly';
  }

  @override
  String homeStatusFussing(String name) {
    return '$name is fussing gently — cradle is soothing';
  }

  @override
  String get homeStatusOffline => 'Cradle is offline — check power and Wi-Fi';

  @override
  String get actionViewCamera => 'View Nursery';

  @override
  String get actionSoothe => 'Soothe Baby';

  @override
  String get actionCallDoctor => 'Call Paediatrician';

  @override
  String get actionNightWatch => 'Night Watch';

  @override
  String get metricHeartRate => 'Heart Rate';

  @override
  String get metricBreathing => 'Breathing';

  @override
  String get metricRoomTemp => 'Room Temp';

  @override
  String get metricHumidity => 'Humidity';

  @override
  String get metricMovement => 'Movement';

  @override
  String get metricComfortScore => 'Comfort Score';

  @override
  String get nightWatchTitle => 'Night Watch Mode';

  @override
  String get nightWatchSubtitle =>
      'Ultra-dim celestial display keeping watch while you rest';

  @override
  String get nightWatchExit => 'Tap anywhere to exit Night Watch';

  @override
  String get nightWatchSunsetSuggestion =>
      'The sun has set. Would you like to enter Night Watch mode?';

  @override
  String get turnOn => 'Turn On';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get severityInfo => 'Info';

  @override
  String get severityNotice => 'Notice';

  @override
  String get severityUrgent => 'Urgent';

  @override
  String get severityEmergency => 'Emergency Alert';

  @override
  String get emergencyCallPediatrician => 'Call Paediatrician Now';

  @override
  String get emergencyViewLiveVideo => 'Open Live Nursery Stream';

  @override
  String get emergencyDismiss => 'I am with the baby';

  @override
  String get aiDisclaimer =>
      'Maatriva AI reports are informational summaries and never substitute professional medical advice. Always contact your pediatrician or emergency services if you are concerned.';

  @override
  String get cradleOfflineTitle => 'Cradle Disconnected';

  @override
  String get cradleOfflineInstructions =>
      'We cannot receive nursery telemetry. Please ensure the cradle power cable is securely connected and your home Wi-Fi is active.';

  @override
  String get themeDawn => 'Dawn Clay (Light)';

  @override
  String get themeMidnight => 'Midnight Clay (Dark)';

  @override
  String get themeSystem => 'Follow System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी (Hindi)';

  @override
  String get reduceMotionLabel => 'Reduce Celestial Animations';

  @override
  String get reduceMotionSubtitle =>
      'Calms floating motions and particle effects for gentle comfort';
}
