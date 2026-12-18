import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Text input for the sign-in and sign-up forms, in the same family as the
/// kit's fields: label above, white box, 1px border, radius 10, and the
/// error in red below it.
///
/// Email and password text is always left-to-right, even on Arabic screens.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.hintText,
    this.inputFormatters,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.isPassword = false,
    this.forceLtr = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? errorText;

  /// Example text shown while the field is empty.
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;

  /// Hides the text and adds a show/hide button.
  final bool isPassword;

  /// Lays the text out left-to-right (emails, passwords, phone numbers).
  final bool forceLtr;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    final l10n = AppLocalizations.of(context);
    final error = widget.errorText;
    final hasError = error != null;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    final ltr = widget.forceLtr || widget.isPassword;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: type.label),
        const SizedBox(height: 7),
        TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          autofocus: widget.autofocus,
          obscureText: widget.isPassword && _obscured,
          autocorrect: !(widget.isPassword || widget.forceLtr),
          enableSuggestions: !(widget.isPassword || widget.forceLtr),
          textDirection: ltr ? TextDirection.ltr : null,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: type.body.copyWith(color: AppColors.ink),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: type.body.copyWith(color: AppColors.muted),
            hintTextDirection: ltr ? TextDirection.ltr : null,
            filled: true,
            fillColor: AppColors.surface,
            isDense: true,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(
              14,
              14,
              14,
              14,
            ),
            enabledBorder: border(
              hasError ? AppColors.danger : AppColors.border,
            ),
            focusedBorder: border(
              hasError ? AppColors.danger : AppColors.orange,
              1.5,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.muted,
                    ),
                  )
                : null,
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(error, style: type.small.copyWith(color: AppColors.danger)),
        ],
      ],
    );
  }
}
