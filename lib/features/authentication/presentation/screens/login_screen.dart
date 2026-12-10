import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/clay/clay.dart';
import '../../../onboarding/providers/onboarding_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/password_reset_sheet.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showServerConfigDialog(BuildContext context) {
    if (!kDebugMode) return;
    final controller = TextEditingController(text: ApiConfig.baseUrl);
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final clay = ClayTheme.of(dialogCtx);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Server IP / URL',
            style: TextStyle(
              fontFamily: 'Fredoka',
              color: clay.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Base URL:\n${ApiConfig.baseUrl}',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: clay.primary,
                ),
              ),
              const SizedBox(height: 12),
              ClayTextField(
                controller: controller,
                label: 'Server URL',
                hintText: 'http://10.63.127.227:3000',
                keyboardType: TextInputType.url,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final prefs = ref.read(sharedPreferencesProvider);
                await prefs.remove('custom_base_url');
                ApiConfig.setCustomBaseUrl(null);
                ref.read(apiClientProvider).setBaseUrl(ApiConfig.baseUrl);
                if (mounted && dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                  setState(() {});
                }
              },
              child: Text('Reset', style: TextStyle(color: clay.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: clay.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () async {
                final newUrl = controller.text.trim();
                if (newUrl.isNotEmpty) {
                  final prefs = ref.read(sharedPreferencesProvider);
                  await prefs.setString('custom_base_url', newUrl);
                  ApiConfig.setCustomBaseUrl(newUrl);
                  ref.read(apiClientProvider).setBaseUrl(ApiConfig.baseUrl);
                  if (mounted && dialogCtx.mounted) {
                    Navigator.pop(dialogCtx);
                    setState(() {});
                  }
                }
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _onLogin() async {
    final isAuthLoading =
        ref.read(authNotifierProvider).status == AuthStatus.loading;
    final isOnboardingLoading = ref.read(onboardingProvider).isLoading;
    if (_isSubmitting || isAuthLoading || isOnboardingLoading) return;

    if (_formKey.currentState?.validate() == true) {
      setState(() => _isSubmitting = true);
      FocusScope.of(context).unfocus();

      try {
        await ref
            .read(authNotifierProvider.notifier)
            .login(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;
    final authState = ref.watch(authNotifierProvider);
    final onboardingState = ref.watch(onboardingProvider);
    final isLoading =
        _isSubmitting ||
        authState.status == AuthStatus.loading ||
        (authState.status == AuthStatus.authenticated &&
            onboardingState.isLoading);

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.status == AuthStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    next.errorMessage!,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: clay.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1 & 2. Maatriva Logo, Visual & Secret Developer Config
                  Center(
                    child: GestureDetector(
                      onLongPress: kDebugMode ? () => _showServerConfigDialog(context) : null,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.warmWhite,
                          border: Border.all(
                            color: AppColors.blush,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.terracotta.withValues(alpha: 0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(12),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/icon/maatriva_icon.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.baby_changing_station_rounded,
                              size: 42,
                              color: AppColors.terracotta,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Brand Name
                  Text(
                    'MAATRIVA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.2,
                      color: clay.primary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // 3 & 4. Headings
                  Text(
                    l10n.loginTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: clay.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.loginSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: clay.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 5, 6, 7, 8. Form Card (Warm White)
                  ClayCard(
                    elevation: 2,
                    surfaceColor: AppColors.warmWhite,
                    border: Border.all(
                      color: AppColors.blush,
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 24,
                    ),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email
                          ClayTextField(
                            controller: _emailController,
                            label: l10n.emailLabel,
                            hintText: l10n.emailHint,
                            prefixIcon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!val.contains('@') ||
                                  !val.contains('.')) {
                                return 'Please enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),

                          // Password
                          ClayTextField(
                            controller: _passwordController,
                            label: l10n.passwordLabel,
                            hintText: l10n.passwordHint,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _onLogin(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: clay.textSecondary,
                                size: 22,
                              ),
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (val.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          // Forgot Password
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                PasswordResetSheet.show(
                                  context,
                                  initialEmail: _emailController.text
                                      .trim(),
                                );
                              },
                              child: Text(
                                l10n.forgotPassword,
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: clay.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Sign In Button
                          ClayButton(
                            text: l10n.signInButton,
                            icon: Icons.login_rounded,
                            variant: ClayButtonVariant.primary,
                            height: 52,
                            isLoading: isLoading,
                            onPressed: _onLogin,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 9. Sign Up Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.dontHaveAccount,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: clay.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.register),
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: clay.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // 10. Privacy & Security Reassurance
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 15,
                        color: clay.textSecondary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Secure, encrypted nursery & health telemetry',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: clay.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
