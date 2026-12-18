import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/list_items.dart';
import '../../l10n/gen/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../campus/campus_models.dart';
import '../profile/profile_providers.dart';
import 'onboarding_scaffold.dart';

/// Onboarding · Complete your profile: name, date of birth and mobile
/// number, asked of everyone (Google accounts included).
class ProfileDetailsScreen extends ConsumerStatefulWidget {
  const ProfileDetailsScreen({super.key});

  @override
  ConsumerState<ProfileDetailsScreen> createState() =>
      _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends ConsumerState<ProfileDetailsScreen> {
  // Pre-filled from the account (Google name, or the one typed at sign-up),
  // or from an earlier visit to this step.
  late final _name = TextEditingController(
    text: ref.read(profileProvider).name,
  );
  late final _phone = TextEditingController(
    text: _localPhone(ref.read(profileProvider).phone),
  );
  late DateTime? _dateOfBirth = ref.read(profileProvider).dateOfBirth;

  /// Field errors show after the first try, then update as you type.
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// `+201012345678` → `01012345678`, the way people type it.
  static String _localPhone(String? stored) =>
      stored == null ? '' : '0${stored.substring(3)}';

  FieldError? get _nameError => validateName(_name.text);
  FieldError? get _phoneError => validatePhone(_phone.text);
  FieldError? get _dateError => validateDateOfBirth(_dateOfBirth);

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final latest = DateTime(today.year - minAge, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _dateOfBirth ?? DateTime(today.year - 18, today.month, today.day),
      firstDate: DateTime(today.year - maxAge, today.month, today.day),
      lastDate: latest,
      initialDatePickerMode: _dateOfBirth == null
          ? DatePickerMode.year
          : DatePickerMode.day,
      helpText: AppLocalizations.of(context).dateOfBirthLabel,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _continue() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _submitted = true);
    if (_nameError != null || _phoneError != null || _dateError != null) {
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(profileProvider.notifier);
    try {
      await controller.setDetails(
        name: _name.text,
        phone: normalizeEgyptianMobile(_phone.text)!,
        dateOfBirth: _dateOfBirth!,
      );
      // Visitors are done here; the router then moves them to home.
      if (ref.read(profileProvider).role == UserRole.visitor) {
        await controller.completeOnboarding();
      } else if (mounted) {
        setState(() => _saving = false);
        await context.push('/onboarding/academic');
      }
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
        showMessage(context, l10n.saveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final date = _dateOfBirth;
    final dateText = date == null
        ? l10n.selectPlaceholder
        : '${MaterialLocalizations.of(context).formatMediumDate(date)}'
              ' · ${l10n.ageValue(ageOn(date, DateTime.now()))}';
    String? error(FieldError? e) =>
        _submitted ? l10n.fieldErrorMessage(e) : null;
    final dateError = error(_dateError);

    return OnboardingScaffold(
      title: l10n.profileDetailsTitle,
      titleStyle: type.heading,
      titleTopGap: 41,
      instructions: l10n.profileDetailsInstructions,
      bottom: AppButton(
        label: l10n.continueButton,
        loading: _saving,
        onPressed: _continue,
      ),
      children: [
        const SizedBox(height: 36),
        AppTextField(
          label: l10n.nameLabel,
          controller: _name,
          errorText: error(_nameError),
          keyboardType: TextInputType.name,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        SelectField(
          title: l10n.dateOfBirthLabel,
          value: dateText,
          onTap: _pickDate,
        ),
        if (dateError != null) ...[
          const SizedBox(height: 6),
          Text(dateError, style: type.small.copyWith(color: AppColors.danger)),
        ],
        const SizedBox(height: 24),
        AppTextField(
          label: l10n.phoneLabel,
          controller: _phone,
          hintText: l10n.phoneHint,
          errorText: error(_phoneError),
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹+\s\-()]')),
          ],
          textInputAction: TextInputAction.done,
          forceLtr: true,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _continue(),
        ),
      ],
    );
  }
}
