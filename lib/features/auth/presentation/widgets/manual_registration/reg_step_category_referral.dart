import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_pill_button.dart';
import '../register_dropdown_field.dart';

class RegStepCategoryReferral extends StatelessWidget {
  final TextEditingController otherCategoryController;
  final TextEditingController referralController;
  final String? mainCategoryName;
  final String? categoryName;
  final bool isOtherCategory;
  final bool isLoading;
  final VoidCallback onSelectMainCategory;
  final VoidCallback onSelectCategory;
  final VoidCallback onCreateAccount;

  const RegStepCategoryReferral({
    super.key,
    required this.otherCategoryController,
    required this.referralController,
    required this.mainCategoryName,
    required this.categoryName,
    required this.isOtherCategory,
    required this.isLoading,
    required this.onSelectMainCategory,
    required this.onSelectCategory,
    required this.onCreateAccount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Industry & Category',
            style: AppTypography.titleLarge.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Select your industry, category and enter an invite code if you have one.',
            style: AppTypography.bodySmall.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),
          RegisterDropdownField(
            hintText: 'Select your Industry / Interests',
            value: mainCategoryName,
            prefixIcon: const Icon(Icons.apartment_outlined, size: 20),
            onTap: onSelectMainCategory,
          ),
          const SizedBox(height: 12),
          RegisterDropdownField(
            hintText: 'Select your Business Category',
            value: isOtherCategory ? 'Other' : categoryName,
            prefixIcon: const Icon(Icons.local_offer_outlined, size: 20),
            onTap: onSelectCategory,
          ),
          if (isOtherCategory) ...[
            const SizedBox(height: 12),
            AppTextField(
              controller: otherCategoryController,
              hintText: 'Specify other category name',
              prefixIcon: const Icon(Icons.edit_note_outlined, size: 20),
            ),
          ],
          const SizedBox(height: 12),
          AppTextField(
            controller: referralController,
            hintText: 'Referral / Invite Code (optional)',
            prefixIcon: const Icon(Icons.card_giftcard_outlined, size: 20),
          ),
          const SizedBox(height: 28),
          PrimaryPillButton(
            label: 'Create account',
            isLoading: isLoading,
            onPressed: onCreateAccount,
            showArrow: true,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
