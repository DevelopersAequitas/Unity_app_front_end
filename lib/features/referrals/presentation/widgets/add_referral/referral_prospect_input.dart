import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class ReferralProspectInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextEditingController? companyController;
  final ValueChanged<String>? onCompanyChanged;

  const ReferralProspectInput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.companyController,
    this.onCompanyChanged,
  });

  InputDecoration _buildDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTypography.bodySmall.copyWith(
        color: AppColor.lightTextTertiary,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 20,
        color: AppColor.lightTextTertiary,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      filled: true,
      fillColor: AppColor.lightSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColor.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColor.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColor.primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Person Name (Required)
        Text(
          'Person Name *',
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          textCapitalization: TextCapitalization.words,
          decoration: _buildDecoration(
            hintText: 'e.g. John Doe',
            prefixIcon: Icons.person_outline_rounded,
          ),
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.5,
            color: AppColor.lightTextPrimary,
          ),
        ),

        // 2. Company Name (Optional)
        if (companyController != null) ...[
          const SizedBox(height: 16),
          Text(
            'Company Name (Optional)',
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: AppColor.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: companyController,
            onChanged: onCompanyChanged,
            textCapitalization: TextCapitalization.words,
            decoration: _buildDecoration(
              hintText: 'e.g. Acme Corporation',
              prefixIcon: Icons.business_outlined,
            ),
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.5,
              color: AppColor.lightTextPrimary,
            ),
          ),
        ],
      ],
    );
  }
}
