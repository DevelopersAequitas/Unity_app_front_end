import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import 'brand_partner_details_form_view.dart';
import 'brand_partner_payment_view.dart';

class BrandPartnerStepBody extends StatelessWidget {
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

  const BrandPartnerStepBody({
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
    if (state.currentStep == 2 && state.application != null && state.selectedPackage != null) {
      return BrandPartnerPaymentView(
        application: state.application!,
        package: state.selectedPackage!,
        isLoading: state.status == BrandPartnerStatus.creatingOrder ||
            state.status == BrandPartnerStatus.verifyingPayment,
        onPay: () => context.read<BrandPartnerBloc>().add(const BrandPartnerPaymentOrderRequested()),
      );
    }
    return BrandPartnerDetailsFormView(
      formKey: formKey,
      state: state,
      companyCtrl: companyCtrl,
      brandCtrl: brandCtrl,
      contactCtrl: contactCtrl,
      emailCtrl: emailCtrl,
      phoneCtrl: phoneCtrl,
      titleCtrl: titleCtrl,
      descCtrl: descCtrl,
      webCtrl: webCtrl,
      logoPath: logoPath,
      bannerPath: bannerPath,
      onLogoPicked: onLogoPicked,
      onBannerPicked: onBannerPicked,
      onSubmit: onSubmit,
    );
  }
}
