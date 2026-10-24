import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../bloc/register_state.dart';
import 'linkedin_category_picker_section.dart';
import 'register_referral_section.dart';

class LinkedInBusinessForm extends StatelessWidget {
  final TextEditingController companyNameController;
  final TextEditingController otherCategoryController;
  final TextEditingController referralController;
  final String? mainCategoryName;
  final String? categoryName;
  final bool isOtherCategory;
  final bool isAiSuggesting;
  final bool isSubmitting;
  final RegisterState state;
  final VoidCallback onSelectMainCategory;
  final VoidCallback onSelectCategory;
  final VoidCallback onDetectWithPgGenie;
  final VoidCallback onValidateReferral;
  final VoidCallback onClearReferral;
  final VoidCallback onSubmit;

  const LinkedInBusinessForm({
    super.key,
    required this.companyNameController,
    required this.otherCategoryController,
    required this.referralController,
    required this.mainCategoryName,
    required this.categoryName,
    required this.isOtherCategory,
    required this.isAiSuggesting,
    required this.isSubmitting,
    required this.state,
    required this.onSelectMainCategory,
    required this.onSelectCategory,
    required this.onDetectWithPgGenie,
    required this.onValidateReferral,
    required this.onClearReferral,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isAiSuggesting)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'PG Genie is detecting your category...',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Company Name Field
        Text(
          'Company / Business Name *',
          style: AppTypography.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColor.darkTextPrimary
                : AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        AppTextField(
          controller: companyNameController,
          hintText: 'e.g. Acme Tech Solutions',
          prefixIcon: const Icon(
            Icons.business_outlined,
            size: 20,
          ),
          textInputAction: TextInputAction.next,
        ),

        const SizedBox(height: 16),

        // Category Picker Section
        LinkedInCategoryPickerSection(
          mainCategoryName: mainCategoryName,
          categoryName: categoryName,
          isOtherCategory: isOtherCategory,
          otherCategoryController: otherCategoryController,
          isAiSuggesting: isAiSuggesting,
          onSelectMainCategory: onSelectMainCategory,
          onSelectCategory: onSelectCategory,
          onDetectWithPgGenie: onDetectWithPgGenie,
        ),

        const SizedBox(height: 16),

        // Referral Code Section
        Text(
          'Referral / Invite Code',
          style: AppTypography.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColor.darkTextPrimary
                : AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        RegisterReferralSection(
          controller: referralController,
          isValidating: state.isReferralValidating,
          validation: state.referralValidation,
          onValidate: onValidateReferral,
          onClear: onClearReferral,
        ),

        const SizedBox(height: 24),

        // Submit Button with Brand Gradient
        PrimaryPillButton(
          label: 'Complete Profile & Join',
          gradient: AppColor.brandGradient,
          height: 48,
          borderRadius: BorderRadius.circular(24),
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : onSubmit,
        ),

        const SizedBox(height: 12),

        Center(
          child: Text(
            'Your verified LinkedIn details will be saved to your Peers Unity profile.',
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w400,
              color: isDark
                  ? AppColor.darkTextDisabled
                  : AppColor.lightTextDisabled,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 32),
      ],
    );
  }
}
