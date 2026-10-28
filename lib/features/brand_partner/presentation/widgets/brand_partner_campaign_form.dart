import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import 'brand_partner_text_field.dart';

class BrandPartnerCampaignForm extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController websiteController;
  final String? startDate;
  final String? endDate;

  const BrandPartnerCampaignForm({
    super.key,
    required this.titleController,
    required this.descriptionController,
    required this.websiteController,
    this.startDate,
    this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Campaign Details', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: titleController,
          label: 'Campaign Headline / Title',
          hintText: 'e.g. Exclusive B2B Innovation Showcase',
          prefixIcon: const Icon(Icons.campaign_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Campaign title is required' : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: descriptionController,
          label: 'Campaign Description',
          hintText: 'Describe your products, services or promotional offer for peers...',
          maxLines: 3,
          prefixIcon: const Icon(Icons.description_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Campaign description is required' : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: websiteController,
          label: 'Website / Landing Page (Optional)',
          hintText: 'https://apexglobal.in',
          keyboardType: TextInputType.url,
          prefixIcon: const Icon(Icons.language_outlined, size: 20),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.stars_rounded, size: 22, color: AppColor.primaryBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sponsorship Tier & Duration',
                        style: AppTypography.labelSmall.copyWith(color: textSec, fontWeight: FontWeight.w500)),
                    Text(
                      (startDate != null && endDate != null)
                          ? '$startDate to $endDate'
                          : 'Select your duration & package in the next step',
                      style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
