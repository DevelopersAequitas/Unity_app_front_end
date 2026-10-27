import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import 'brand_partner_asset_picker.dart';
import 'brand_partner_campaign_form.dart';
import 'brand_partner_company_form.dart';
import 'brand_partner_package_card.dart';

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
    final now = DateTime.now();
    final pkg = state.selectedPackage ?? (state.packages.isNotEmpty ? state.packages.first : null);
    final months = pkg?.durationMonths ?? 1;
    final startStr = now.toIso8601String().split('T').first;
    final endStr = now.add(Duration(days: months * 30)).toIso8601String().split('T').first;

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          BrandPartnerPackageCard(
            packages: state.packages,
            selectedPackage: state.selectedPackage,
            onSelect: (p) => context.read<BrandPartnerBloc>().add(BrandPartnerPackageSelected(p)),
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
            startDate: startStr,
            endDate: endStr,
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
            label: 'Submit & Verify Email',
            isLoading: state.status == BrandPartnerStatus.submittingApplication,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
