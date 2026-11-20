import 'package:flutter/material.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';

class PasswordResetSheet extends StatefulWidget {
  final String? initialEmail;

  const PasswordResetSheet({super.key, this.initialEmail});

  static Future<void> show(BuildContext context, {String? initialEmail}) {
    return ClaySheet.show(
      context: context,
      title: context.l10n.resetPasswordTitle,
      builder: (ctx) => PasswordResetSheet(initialEmail: initialEmail),
    );
  }

  @override
  State<PasswordResetSheet> createState() => _PasswordResetSheetState();
}

class _PasswordResetSheetState extends State<PasswordResetSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _isSent = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() => _isLoading = true);

    // Simulate sending reset link
    await Future.delayed(const Duration(milliseconds: 700));

    if (mounted) {
      setState(() {
        _isLoading = false;
        _isSent = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final l10n = context.l10n;

    if (_isSent) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClayIconBubble(
              icon: Icons.mark_email_read_rounded,
              color: clay.success,
              size: 64,
              iconSize: 32,
            ),
            const SizedBox(height: 16),
            Text(
              'Reset Link Sent',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: clay.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your inbox at ${_emailController.text} for instructions to choose a new password.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                color: clay.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ClayButton(
              text: l10n.done,
              variant: ClayButtonVariant.primary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.resetPasswordSubtitle,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                color: clay.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ClayTextField(
              controller: _emailController,
              label: l10n.emailLabel,
              hintText: l10n.emailHint,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter your email';
                }
                if (!val.contains('@') || !val.contains('.')) {
                  return 'Please enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ClayButton(
              text: l10n.sendResetLink,
              icon: Icons.send_rounded,
              variant: ClayButtonVariant.primary,
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
