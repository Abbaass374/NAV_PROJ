import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../l10n/gen/app_localizations.dart';
import 'auth_failure.dart';
import 'auth_messages.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'validators.dart';

/// Sign in with email and password, with "Forgot password?".
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;
  bool _loading = false;

  /// "Wrong email or password", shown under the password field.
  AuthFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  FieldError? get _emailError => validateEmail(_email.text);
  FieldError? get _passwordError => validateExistingPassword(_password.text);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _failure = null;
    });
    if (_emailError != null || _passwordError != null) return;

    final l10n = AppLocalizations.of(context);
    final auth = ref.read(authRepositoryProvider);
    setState(() => _loading = true);
    try {
      await auth.signInWithEmail(email: _email.text, password: _password.text);
      TextInput.finishAutofillContext();
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.failure == AuthFailure.invalidCredentials ||
          e.failure == AuthFailure.invalidEmail) {
        setState(() => _failure = e.failure);
      } else {
        showMessage(context, l10n.authFailureMessage(e.failure));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final sent = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (_) => _ResetPasswordSheet(initialEmail: _email.text.trim()),
    );
    if (sent != null && mounted) {
      showMessage(
        context,
        AppLocalizations.of(context).resetPasswordSent(sent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    String? show(FieldError? e) =>
        _submitted ? l10n.fieldErrorMessage(e) : null;
    void changed(String _) {
      if (_submitted || _failure != null) {
        setState(() => _failure = null);
      }
    }

    return AuthFormScaffold(
      title: l10n.signInTitle,
      subtitle: l10n.signInSubtitle,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.emailLabel,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                forceLtr: true,
                errorText: show(_emailError),
                onChanged: changed,
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: l10n.passwordLabel,
                controller: _password,
                isPassword: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                errorText: _failure != null
                    ? l10n.authFailureMessage(_failure!)
                    : show(_passwordError),
                onChanged: changed,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _loading ? null : _forgotPassword,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            ),
            child: Text(
              l10n.forgotPassword,
              style: type.label.copyWith(color: AppColors.orange),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: l10n.signInButton,
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        AuthSwitchPrompt(
          prompt: l10n.noAccountPrompt,
          action: l10n.signUpLink,
          onTap: _loading ? null : () => context.pushReplacement('/sign-up'),
        ),
      ],
    );
  }
}

/// Asks for the email and sends Firebase's reset link. Pops with the email
/// once sent. The confirmation is the same whether or not an account
/// exists, so the form can't be used to find out who has one.
class _ResetPasswordSheet extends ConsumerStatefulWidget {
  const _ResetPasswordSheet({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_ResetPasswordSheet> createState() =>
      _ResetPasswordSheetState();
}

class _ResetPasswordSheetState extends ConsumerState<_ResetPasswordSheet> {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _submitted = true);
    if (validateEmail(_email.text) != null) return;
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) Navigator.of(context).pop(email);
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.failure == AuthFailure.invalidCredentials) {
        // No such account: confirm anyway.
        Navigator.of(context).pop(email);
      } else {
        setState(() => _loading = false);
        showMessage(context, l10n.authFailureMessage(e.failure));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.resetPasswordTitle, style: type.heading),
          const SizedBox(height: 8),
          Text(
            l10n.resetPasswordInstructions,
            style: type.body.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: l10n.emailLabel,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            forceLtr: true,
            autofocus: widget.initialEmail.isEmpty,
            textInputAction: TextInputAction.send,
            errorText: _submitted
                ? l10n.fieldErrorMessage(validateEmail(_email.text))
                : null,
            onChanged: (_) {
              if (_submitted) setState(() {});
            },
            onSubmitted: (_) => _send(),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: l10n.sendResetLink,
            loading: _loading,
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}
