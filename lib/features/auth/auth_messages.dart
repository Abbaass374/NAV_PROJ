import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../profile/uni_email_repository.dart';
import 'auth_failure.dart';
import 'validators.dart';

extension AuthMessages on AppLocalizations {
  String authFailureMessage(AuthFailure failure) => switch (failure) {
    AuthFailure.invalidCredentials => authInvalidCredentials,
    AuthFailure.emailInUse => authEmailInUse,
    AuthFailure.weakPassword => authWeakPassword,
    AuthFailure.invalidEmail => errorInvalidEmail,
    AuthFailure.userDisabled => authUserDisabled,
    AuthFailure.network => authNetwork,
    AuthFailure.tooManyRequests => authTooManyRequests,
    AuthFailure.googleNotConfigured => authGoogleNotConfigured,
    AuthFailure.unknown => authUnknown,
  };

  String uniEmailFailureMessage(UniEmailException e) => switch (e.failure) {
    UniEmailFailure.notUniversityEmail => errorNotUniversityEmail,
    UniEmailFailure.emailTaken => uniEmailTaken,
    UniEmailFailure.wrongCode => wrongCode(e.triesLeft ?? 0),
    UniEmailFailure.noCode || UniEmailFailure.codeExpired => codeExpired,
    UniEmailFailure.tooManyTries => tooManyCodeTries,
    UniEmailFailure.tooSoon => waitBeforeResend(e.retryAfterSeconds ?? 30),
    UniEmailFailure.dailyLimit => dailyCodeLimit,
    UniEmailFailure.unavailable => codesUnavailable,
    UniEmailFailure.network => authNetwork,
    UniEmailFailure.alreadyVerified || UniEmailFailure.unknown => authUnknown,
  };

  String? fieldErrorMessage(FieldError? error) => switch (error) {
    null => null,
    FieldError.required => errorRequired,
    FieldError.invalidEmail => errorInvalidEmail,
    FieldError.passwordTooShort => errorPasswordTooShort(minPasswordLength),
    FieldError.passwordsDontMatch => errorPasswordsDontMatch,
    FieldError.tooLong => errorTooLong,
    FieldError.invalidPhone => errorInvalidPhone,
    FieldError.tooYoung => errorTooYoung(minAge),
    FieldError.invalidDateOfBirth => errorInvalidDateOfBirth,
    FieldError.notUniversityEmail => errorNotUniversityEmail,
  };
}

/// Shows [message] in a snackbar, replacing any that's showing.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
