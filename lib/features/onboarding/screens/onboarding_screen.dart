import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/providers.dart';
import '../../../core/theme/clay_theme.dart';
import '../../../shared/widgets/clay/clay.dart';
import '../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../devices/providers/device_provider.dart';
import '../presentation/widgets/baby_setup_step.dart';
import '../presentation/widgets/celestial_onboarding_welcome.dart';
import '../presentation/widgets/cradle_pairing_step.dart';
import '../presentation/widgets/family_invite_step.dart';
import '../presentation/widgets/permission_explanation_sheet.dart';
import '../providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isActionLoading = false;
  String? _formErrorMessage;

  // Baby Step Form State
  final _babyFormKey = GlobalKey<FormState>();
  final _babyNameController = TextEditingController();
  final _babyDobController = TextEditingController();
  DateTime? _selectedBabyDob;
  String _babyGender = 'Female';
  final _babyWeightController = TextEditingController();
  final _babyHeightController = TextEditingController();
  String? _babyBloodGroup;

  // Cradle Step Form State
  final _deviceFormKey = GlobalKey<FormState>();
  final _deviceIdController = TextEditingController();

  // Family Step Form State
  final _familyFormKey = GlobalKey<FormState>();
  final _caregiverNameController = TextEditingController();
  final _caregiverPhoneController = TextEditingController();

  @override
  void dispose() {
    _babyNameController.dispose();
    _babyDobController.dispose();
    _babyWeightController.dispose();
    _babyHeightController.dispose();
    _deviceIdController.dispose();
    _caregiverNameController.dispose();
    _caregiverPhoneController.dispose();
    super.dispose();
  }

  void _onWelcomeContinue() {
    // Show friendly permission explanation dialog before proceeding
    PermissionExplanationSheet.show(
      context,
      onGrant: () {
        ref.read(onboardingProvider.notifier).completeWelcome();
      },
      onDismiss: () {
        ref.read(onboardingProvider.notifier).completeWelcome();
      },
    );
  }

  void _onWelcomeSkip() {
    ref.read(onboardingProvider.notifier).completeWelcome();
  }

  Future<void> _saveBaby() async {
    if (_babyFormKey.currentState?.validate() != true) return;
    if (_selectedBabyDob == null) {
      setState(
        () => _formErrorMessage = 'Please choose baby\'s date of birth.',
      );
      return;
    }

    setState(() {
      _isActionLoading = true;
      _formErrorMessage = null;
    });

    try {
      final babyRepo = ref.read(babyRepositoryProvider);
      final weight = double.tryParse(_babyWeightController.text.trim());
      final height = double.tryParse(_babyHeightController.text.trim());

      await babyRepo.createBaby(
        name: _babyNameController.text.trim(),
        birthDate: _selectedBabyDob!,
        gender: _babyGender,
        bloodGroup: _babyBloodGroup,
        birthWeight: weight,
        birthHeight: height,
      );

      await ref.read(dashboardProvider.notifier).refresh();
      ref
          .read(onboardingProvider.notifier)
          .nextStep(OnboardingStep.devicePairing);
    } catch (e) {
      setState(() => _formErrorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _pairCradle() async {
    if (_deviceFormKey.currentState?.validate() != true) return;

    setState(() {
      _isActionLoading = true;
      _formErrorMessage = null;
    });

    try {
      final deviceRepo = ref.read(deviceRepositoryProvider);
      final babyRepo = ref.read(babyRepositoryProvider);

      final babies = await babyRepo.getBabies();
      if (babies.isEmpty) {
        throw Exception('No baby registered. Complete baby setup first.');
      }

      await deviceRepo.pairDevice(
        registrationKey: _deviceIdController.text.trim(),
        babyId: babies.first.id,
      );

      await ref.read(deviceProvider.notifier).loadDevices();
      await ref.read(dashboardProvider.notifier).refresh();

      ref
          .read(onboardingProvider.notifier)
          .nextStep(OnboardingStep.caregiverSetup);
    } catch (e) {
      setState(() => _formErrorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  void _skipPairing() {
    ref
        .read(onboardingProvider.notifier)
        .nextStep(OnboardingStep.caregiverSetup);
  }

  Future<void> _completeCaregiver() async {
    final name = _caregiverNameController.text.trim();
    final phone = _caregiverPhoneController.text.trim();

    setState(() {
      _isActionLoading = true;
      _formErrorMessage = null;
    });

    try {
      if (name.isNotEmpty && phone.isNotEmpty) {
        await ref
            .read(onboardingProvider.notifier)
            .completeCaregiverSetup(name: name, phone: phone);
      } else {
        await ref.read(onboardingProvider.notifier).completeOnboarding();
      }
    } catch (e) {
      setState(() => _formErrorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  void _skipCaregiver() {
    ref.read(onboardingProvider.notifier).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final clay = ClayTheme.of(context);

    if (onboardingState.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: clay.primary)),
      );
    }

    Widget currentWidget;
    switch (onboardingState.currentStep) {
      case OnboardingStep.welcome:
        currentWidget = CelestialOnboardingWelcome(
          onContinue: _onWelcomeContinue,
          onSkip: _onWelcomeSkip,
        );
        break;
      case OnboardingStep.profileSetup:
      case OnboardingStep.babyRegister:
        currentWidget = BabySetupStep(
          formKey: _babyFormKey,
          nameController: _babyNameController,
          dobController: _babyDobController,
          selectedDob: _selectedBabyDob,
          onDobSelected: (date) => setState(() => _selectedBabyDob = date),
          gender: _babyGender,
          onGenderChanged: (g) => setState(() => _babyGender = g),
          weightController: _babyWeightController,
          heightController: _babyHeightController,
          bloodGroup: _babyBloodGroup,
          onBloodGroupChanged: (bg) => setState(() => _babyBloodGroup = bg),
          isLoading: _isActionLoading,
          errorMessage: _formErrorMessage,
          onSave: _saveBaby,
        );
        break;
      case OnboardingStep.devicePairing:
        currentWidget = CradlePairingStep(
          controller: _deviceIdController,
          formKey: _deviceFormKey,
          isLoading: _isActionLoading,
          errorMessage: _formErrorMessage,
          onPair: _pairCradle,
          onSkip: _skipPairing,
        );
        break;
      case OnboardingStep.caregiverSetup:
        currentWidget = FamilyInviteStep(
          formKey: _familyFormKey,
          nameController: _caregiverNameController,
          phoneController: _caregiverPhoneController,
          isLoading: _isActionLoading,
          errorMessage: _formErrorMessage,
          onInvite: _completeCaregiver,
          onSkip: _skipCaregiver,
        );
        break;
      case OnboardingStep.completed:
        currentWidget = const Center(child: CircularProgressIndicator());
        break;
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CelestialBackground(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: currentWidget,
          ),
        ],
      ),
    );
  }
}
