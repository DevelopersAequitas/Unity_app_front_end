import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class RegStepCompany extends StatelessWidget {
  final TextEditingController companyNameController;
  final TextEditingController websiteController;
  final TextEditingController? locationController;
  final VoidCallback onNext;
  final bool isLoading;

  const RegStepCompany({
    super.key,
    required this.companyNameController,
    required this.websiteController,
    this.locationController,
    required this.onNext,
    this.isLoading = false,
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
            'Company Details',
            style: AppTypography.titleLarge.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tell us about your organization to get started with Peers Global.',
            style: AppTypography.bodySmall.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 24),
          AppTextField(
            controller: companyNameController,
            hintText: 'Company name',
            prefixIcon: const Icon(Icons.business_center_outlined, size: 20),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: websiteController,
            hintText: 'Company website (optional)',
            keyboardType: TextInputType.url,
            prefixIcon: const Icon(Icons.language_outlined, size: 20),
          ),
          if (locationController != null) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: locationController!,
              hintText: 'City / Location (optional)',
              prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
            ),
          ],
          const SizedBox(height: 36),
          PrimaryPillButton(
            label: 'Next',
            isLoading: isLoading,
            onPressed: onNext,
            showArrow: true,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
