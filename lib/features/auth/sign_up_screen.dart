import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/locale_provider.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../l10n/gen/app_localizations.dart';
import '../profile/profile_providers.dart';
import '../profile/profile_repository.dart';
import 'auth_failure.dart';
import 'auth_messages.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'validators.dart';

/// Create an account with name, email and password. Firebase sends the
/// verification email; the router then moves on to onboarding.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// Field errors show after the first submit, then update as you type.
  bool _submitted = false;
  bool _loading = false;

  /// Errors only Firebase can know (email taken, weak password).
  AuthFailure? _emailFailure;
  AuthFailure? _passwordFailure;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  FieldError? get _nameError => validateName(_name.text);
  FieldError? get _emailError => validateEmail(_email.text);
  FieldError? get _passwordError => validateNewPassword(_password.text);
  FieldError? get _confirmError =>
      validateConfirmPassword(_password.text, _confirm.text);

  bool get _valid =>
      _nameError == null &&
      _emailError == null &&
      _passwordError == null &&
      _confirmError == null;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _emailFailure = null;
      _passwordFailure = null;
    });
    if (!_valid) return;

    final l10n = AppLocalizations.of(context);
    // Read everything needed before awaiting: once the account exists the
    // router replaces this screen.
    final auth = ref.read(authRepositoryProvider);
    final profiles = ref.read(profileRepositoryProvider);
    final language = profileLanguage(ref.read(localeProvider));
    final name = _name.text.trim();

    setState(() => _loading = true);
    try {
      await auth.signUpWithEmail(
        name: name,
        email: _email.text,
        password: _password.text,
      );
      TextInput.finishAutofillContext();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.failure) {
          case AuthFailure.emailInUse || AuthFailure.invalidEmail:
            _emailFailure = e.failure;
          case AuthFailure.weakPassword:
            _passwordFailure = e.failure;
          default:
            showMessage(context, l10n.authFailureMessage(e.failure));
        }
        _loading = false;
      });
      return;
    }

    // Save the typed name with the profile. The profile may already have
    // been created from the account (before its name was set), so update
    // it too. If this fails the profile keeps the email-based name.
    final user = auth.currentUser;
    if (user != null) {
      try {
        await profiles.createIfMissing(user, locale: language, name: name);
        await profiles.update(user.uid, {'name': name});
      } on Object catch (e) {
        debugPrint('Saving the name failed: $e');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? show(FieldError? e) =>
        _submitted ? l10n.fieldErrorMessage(e) : null;
    void changed(String _) {
      if (_submitted) setState(() {});
    }

    return AuthFormScaffold(
      title: l10n.signUpTitle,
      subtitle: l10n.signUpSubtitle,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.nameLabel,
                controller: _name,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.name],
                errorText: show(_nameError),
                onChanged: changed,
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: l10n.emailLabel,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                forceLtr: true,
                errorText: _emailFailure != null
                    ? l10n.authFailureMessage(_emailFailure!)
                    : show(_emailError),
                onChanged: (v) {
                  _emailFailure = null;
                  changed(v);
                },
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: l10n.passwordLabel,
                controller: _password,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                errorText: _passwordFailure != null
                    ? l10n.authFailureMessage(_passwordFailure!)
                    : show(_passwordError),
                onChanged: (v) {
                  _passwordFailure = null;
                  changed(v);
                },
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: l10n.confirmPasswordLabel,
                controller: _confirm,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                errorText: show(_confirmError),
                onChanged: changed,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        AppButton(
          label: l10n.createAccountButton,
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        AuthSwitchPrompt(
          prompt: l10n.haveAccountPrompt,
          action: l10n.signInLink,
          onTap: _loading ? null : () => context.pushReplacement('/sign-in'),
        ),
      ],
    );
  }
}
