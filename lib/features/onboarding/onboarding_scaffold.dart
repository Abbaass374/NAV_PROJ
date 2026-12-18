import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/navigation_widgets.dart';

/// Shared frame for the onboarding steps: back chevron, large title,
/// optional instructions, content and a button pinned to the bottom.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.title,
    required this.titleStyle,
    required this.children,
    this.instructions,
    this.bottom,
    this.titleTopGap = 31,
    this.onBack,
  });

  final String title;
  final TextStyle titleStyle;
  final String? instructions;
  final List<Widget> children;
  final Widget? bottom;
  final double titleTopGap;

  /// Replaces the default back action (pop, else the previous step).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 2),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PlainBackButton(
                    onPressed:
                        onBack ??
                        () => context.canPop()
                            ? context.pop()
                            : context.go('/onboarding/role'),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: titleTopGap),
                      Text(title, style: titleStyle),
                      if (instructions != null) ...[
                        const SizedBox(height: 11),
                        Text(
                          instructions!,
                          style: type.body.copyWith(color: AppColors.muted),
                        ),
                      ],
                      ...children,
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
