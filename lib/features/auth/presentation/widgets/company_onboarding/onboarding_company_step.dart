import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class OnboardingCompanyStep extends StatelessWidget {
  final TextEditingController companyController;
  final TextEditingController designationController;
  final VoidCallback onNext;

  const OnboardingCompanyStep({
    super.key,
    required this.companyController,
    required this.designationController,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          "What's your company name?",
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tell us about your business or enterprise to help peers find you.',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: companyController,
          hintText: 'Company or Business name',
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: designationController,
          hintText: 'Your designation (e.g. Founder, CEO, Director)',
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onNext(),
        ),
        const Spacer(),
        PrimaryPillButton(
          label: 'Next',
          onPressed: onNext,
          showArrow: true,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
