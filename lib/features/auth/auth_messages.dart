import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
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

  String? fieldErrorMessage(FieldError? error) => switch (error) {
    null => null,
    FieldError.required => errorRequired,
    FieldError.invalidEmail => errorInvalidEmail,
    FieldError.passwordTooShort => errorPasswordTooShort(minPasswordLength),
    FieldError.passwordsDontMatch => errorPasswordsDontMatch,
    FieldError.tooLong => errorTooLong,
  };
}

/// Shows [message] in a snackbar, replacing any that's showing.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
