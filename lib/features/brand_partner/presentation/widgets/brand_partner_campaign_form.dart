import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import 'brand_partner_text_field.dart';

class BrandPartnerCampaignForm extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController websiteController;

  const BrandPartnerCampaignForm({
    super.key,
    required this.titleController,
    required this.descriptionController,
    required this.websiteController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campaign Details',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: titleController,
          label: 'Campaign Headline / Title',
          hintText: 'e.g. Exclusive B2B Innovation Showcase',
          prefixIcon: const Icon(Icons.campaign_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Campaign title is required'
              : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: descriptionController,
          label: 'Campaign Description',
          hintText:
              'Describe your products, services or promotional offer for peers...',
          maxLines: 3,
          prefixIcon: const Icon(Icons.description_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Campaign description is required'
              : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: websiteController,
          label: 'Website / Landing Page (Optional)',
          hintText: 'https://apexglobal.in',
          keyboardType: TextInputType.url,
          prefixIcon: const Icon(Icons.language_outlined, size: 20),
        ),
      ],
    );
  }
}
