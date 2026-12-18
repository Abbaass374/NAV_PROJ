import 'package:campus_nav/core/theme/app_theme.dart';
import 'package:campus_nav/core/theme/app_typography.dart';
import 'package:campus_nav/core/widgets/app_button.dart';
import 'package:campus_nav/core/widgets/app_text_field.dart';
import 'package:campus_nav/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child, {String lang = 'en'}) =>
    tester.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        theme: AppTheme.light(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    );

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

void main() {
  setUpAll(() => AppTypography.useGoogleFonts = false);

  testWidgets('shows the label and the error text', (tester) async {
    await _pump(
      tester,
      AppTextField(
        label: 'Email',
        controller: TextEditingController(),
        errorText: 'Enter a valid email address',
      ),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets('password is hidden until the eye is tapped', (tester) async {
    await _pump(
      tester,
      AppTextField(
        label: 'Password',
        controller: TextEditingController(text: 'secret123'),
        isPassword: true,
      ),
    );
    expect(_editable(tester).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(_editable(tester).obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('email stays left-to-right on Arabic screens', (tester) async {
    await _pump(
      tester,
      AppTextField(
        label: 'البريد الإلكتروني',
        controller: TextEditingController(),
        forceLtr: true,
      ),
      lang: 'ar',
    );
    expect(_editable(tester).textDirection, TextDirection.ltr);
  });

  testWidgets('a loading button shows a spinner and ignores taps', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      AppButton(label: 'Sign in', loading: true, onPressed: () => taps++),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });
}
