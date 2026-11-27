import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../bloc/brand_partner_state.dart';
import 'brand_partner_asset_picker.dart';
import 'brand_partner_campaign_form.dart';
import 'brand_partner_company_form.dart';

class BrandPartnerDetailsFormView extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final BrandPartnerState state;
  final TextEditingController companyCtrl;
  final TextEditingController brandCtrl;
  final TextEditingController contactCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final TextEditingController webCtrl;
  final String? logoPath;
  final String? bannerPath;
  final ValueChanged<String> onLogoPicked;
  final ValueChanged<String> onBannerPicked;
  final VoidCallback onSubmit;

  const BrandPartnerDetailsFormView({
    super.key,
    required this.formKey,
    required this.state,
    required this.companyCtrl,
    required this.brandCtrl,
    required this.contactCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.titleCtrl,
    required this.descCtrl,
    required this.webCtrl,
    required this.logoPath,
    required this.bannerPath,
    required this.onLogoPicked,
    required this.onBannerPicked,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkSurface : const Color(0xFFF4F7FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? AppColor.darkBorder
                    : AppColor.primaryBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons-svg/brand_partner_2d.svg',
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,
                  placeholderBuilder: (_) => const Icon(
                    Icons.handshake_rounded,
                    size: 40,
                    color: AppColor.primaryBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Become an Official Brand Partner',
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Fill out your business details below to customize your brand campaign.',
                        style: AppTypography.bodySmall.copyWith(
                          color: textSec,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          BrandPartnerCompanyForm(
            companyController: companyCtrl,
            brandController: brandCtrl,
            contactController: contactCtrl,
            emailController: emailCtrl,
            phoneController: phoneCtrl,
          ),
          const SizedBox(height: 16),
          BrandPartnerCampaignForm(
            titleController: titleCtrl,
            descriptionController: descCtrl,
            websiteController: webCtrl,
          ),
          const SizedBox(height: 16),
          BrandPartnerAssetPicker(
            logoPath: logoPath,
            bannerPath: bannerPath,
            onLogoPicked: onLogoPicked,
            onBannerPicked: onBannerPicked,
          ),
          const SizedBox(height: 24),
          PrimaryPillButton(
            label: 'Continue to Packages',
            iconData: Icons.arrow_forward_rounded,
            isLoading: state.status == BrandPartnerStatus.submittingApplication,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
