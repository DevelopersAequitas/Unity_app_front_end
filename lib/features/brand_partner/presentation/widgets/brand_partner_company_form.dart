import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import 'brand_partner_text_field.dart';

class BrandPartnerCompanyForm extends StatelessWidget {
  final TextEditingController companyController;
  final TextEditingController brandController;
  final TextEditingController contactController;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  const BrandPartnerCompanyForm({
    super.key,
    required this.companyController,
    required this.brandController,
    required this.contactController,
    required this.emailController,
    required this.phoneController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Company & Brand Info', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: companyController,
          label: 'Company Name',
          hintText: 'e.g. Apex Global Innovations LLP',
          prefixIcon: const Icon(Icons.business_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Company name is required' : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: brandController,
          label: 'Brand / Trade Name',
          hintText: 'e.g. Apex Tech',
          prefixIcon: const Icon(Icons.stars_outlined, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Brand name is required' : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: contactController,
          label: 'Contact Person Name',
          hintText: 'Full legal or representative name',
          prefixIcon: const Icon(Icons.person_outline, size: 20),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Contact name is required' : null,
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: emailController,
          label: 'Business Email (for OTP verification)',
          hintText: 'partner@example.com',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email is required';
            if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
            return null;
          },
        ),
        const SizedBox(height: 12),
        BrandPartnerTextField(
          controller: phoneController,
          label: 'Contact Mobile Number',
          hintText: '10-digit mobile number',
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone_outlined, size: 20),
          validator: (v) => (v == null || v.trim().length < 10) ? 'Enter a valid phone' : null,
        ),
      ],
    );
  }
}
