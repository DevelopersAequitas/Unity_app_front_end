import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class RegStepName extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final VoidCallback onNext;

  const RegStepName({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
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
          "What's your name?",
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please enter your official legal or business name.',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: firstNameController,
          hintText: 'First name',
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: lastNameController,
          hintText: 'Last name',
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
