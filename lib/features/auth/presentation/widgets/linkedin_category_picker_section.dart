import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';
import 'register_dropdown_field.dart';

class LinkedInCategoryPickerSection extends StatelessWidget {
  final String? mainCategoryName;
  final String? categoryName;
  final bool isOtherCategory;
  final TextEditingController otherCategoryController;
  final bool isAiSuggesting;
  final VoidCallback onSelectMainCategory;
  final VoidCallback onSelectCategory;
  final VoidCallback onDetectWithPgGenie;

  const LinkedInCategoryPickerSection({
    super.key,
    required this.mainCategoryName,
    required this.categoryName,
    required this.isOtherCategory,
    required this.otherCategoryController,
    required this.isAiSuggesting,
    required this.onSelectMainCategory,
    required this.onSelectCategory,
    required this.onDetectWithPgGenie,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Industry / Interests Header with PG Genie action
        Row(
          children: [
            Expanded(
              child: Text(
                'Select Industry / Interests *',
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: isAiSuggesting ? null : onDetectWithPgGenie,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: Color(0xFF8B5CF6),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Detect with PG Genie',
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF8B5CF6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RegisterDropdownField(
          hintText: 'Select Industry / Interests',
          value: mainCategoryName,
          prefixIcon: const Icon(
            Icons.category_outlined,
            size: 20,
            color: Color(0xFF64748B),
          ),
          onTap: onSelectMainCategory,
        ),
        const SizedBox(height: 16),
        Text(
          'Select Business Category *',
          style: AppTypography.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        RegisterDropdownField(
          hintText: mainCategoryName == null
              ? 'Select Industry / Interests first'
              : 'Select Business Category',
          value: categoryName,
          prefixIcon: const Icon(
            Icons.account_tree_outlined,
            size: 20,
            color: Color(0xFF64748B),
          ),
          onTap: onSelectCategory,
        ),
        if (isOtherCategory) ...[
          const SizedBox(height: 16),
          Text(
            'Custom Category Name *',
            style: AppTypography.titleMedium.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: otherCategoryController,
            hintText: 'Enter your business category',
            prefixIcon: const Icon(
              Icons.edit_note_rounded,
              size: 20,
            ),
          ),
        ],
      ],
    );
  }
}
