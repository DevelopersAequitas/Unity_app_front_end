import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import '../widgets/brand_partner_step_body.dart';
import 'brand_partner_submitted_screen.dart';

class BecomeBrandPartnerScreen extends StatelessWidget {
  const BecomeBrandPartnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    BrandPartnerBloc? bloc;
    try {
      bloc = context.read<BrandPartnerBloc>();
    } catch (_) {}

    if (bloc != null && !bloc.isClosed) {
      return const _BecomeBrandPartnerView();
    }

    return BlocProvider<BrandPartnerBloc>(
      create: (_) => AppDependencies.brandPartnerBloc,
      child: const _BecomeBrandPartnerView(),
    );
  }
}

class _BecomeBrandPartnerView extends StatefulWidget {
  const _BecomeBrandPartnerView();

  @override
  State<_BecomeBrandPartnerView> createState() => _BecomeBrandPartnerViewState();
}

class _BecomeBrandPartnerViewState extends State<_BecomeBrandPartnerView> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController(), _brandCtrl = TextEditingController();
  final _contactCtrl = TextEditingController(), _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(), _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController(), _webCtrl = TextEditingController();
  String? _logoPath;
  String? _bannerPath;

  @override
  void initState() {
    super.initState();
    context.read<BrandPartnerBloc>().add(const BrandPartnerPackagesFetchRequested());
    final profile = context.read<ProfileBloc>().state.profile;
    if (profile != null) {
      _prefill(profile);
    } else {
      context.read<ProfileBloc>().add(const ProfileFetchRequested());
      _prefillFromCache();
    }
  }

  void _prefill(ProfileEntity p) {
    if (_companyCtrl.text.isEmpty && p.companyName != null) _companyCtrl.text = p.companyName!;
    if (_brandCtrl.text.isEmpty) _brandCtrl.text = p.companyName ?? '';
    if (_contactCtrl.text.isEmpty && p.displayName.isNotEmpty) _contactCtrl.text = p.displayName;
    if (_emailCtrl.text.isEmpty && p.email != null) _emailCtrl.text = p.email!;
    if (_webCtrl.text.isEmpty && p.businessWebsite != null) _webCtrl.text = p.businessWebsite!;
    if (_phoneCtrl.text.isEmpty) {
      final raw = p.phone ?? p.secondaryMobile;
      if (raw != null && raw.isNotEmpty) _phoneCtrl.text = _cleanPhone(raw);
    }
    if (_phoneCtrl.text.isEmpty) _prefillFromCache();
  }

  void _prefillFromCache() {
    try {
      final user = Hive.box(AppCacheBoxes.authBox).get(AppCacheKeys.authUser);
      if (user is Map && _phoneCtrl.text.isEmpty) {
        final ph = user['phone'] ?? user['mobile'] ?? user['phone_number'];
        if (ph != null) _phoneCtrl.text = _cleanPhone(ph.toString());
      }
    } catch (_) {}
  }

  String _cleanPhone(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) return d.substring(2);
    return d.length > 10 && d.startsWith('0') ? d.substring(1) : (d.length >= 10 ? d.substring(d.length - 10) : raw.trim());
  }

  @override
  void dispose() {
    for (final c in [_companyCtrl, _brandCtrl, _contactCtrl, _emailCtrl, _phoneCtrl, _titleCtrl, _descCtrl, _webCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submitForm(BrandPartnerState state) {
    if (!_formKey.currentState!.validate()) return;
    final pkg = state.selectedPackage ?? (state.packages.isNotEmpty ? state.packages.first : null);
    if (pkg == null) { AppSnackBar.showError(context, 'Please select a package'); return; }
    final now = DateTime.now();
    final payload = {
      'package_id': pkg.id,
      'company_name': _companyCtrl.text.trim(),
      'brand_name': _brandCtrl.text.trim(),
      'contact_person_name': _contactCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'mobile_number': _phoneCtrl.text.trim(),
      'website_url': _webCtrl.text.trim().isNotEmpty ? _webCtrl.text.trim() : null,
      'campaign_title': _titleCtrl.text.trim(),
      'campaign_description': _descCtrl.text.trim(),
      'requested_start_date': now.toIso8601String().split('T').first,
      'requested_end_date': now.add(Duration(days: pkg.durationMonths * 30)).toIso8601String().split('T').first,
      'source': 'website',
    };
    debugPrint('📋 [BRAND_PARTNER_SUBMIT] Submitting form payload: $payload');
    context.read<BrandPartnerBloc>().add(BrandPartnerApplicationSubmitted(
      data: payload,
      logoPath: _logoPath,
      bannerPath: _bannerPath,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileBloc, ProfileState>(
          listener: (_, ps) => ps.profile != null ? _prefill(ps.profile!) : null,
        ),
        BlocListener<BrandPartnerBloc, BrandPartnerState>(
          listenWhen: (p, c) => p.status != c.status || p.errorMessage != c.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null) AppSnackBar.showError(context, state.errorMessage!);
            if (state.status == BrandPartnerStatus.applicationSubmitted && state.application != null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BrandPartnerSubmittedScreen(
                    application: state.application!,
                    package: state.selectedPackage,
                  ),
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<BrandPartnerBloc, BrandPartnerState>(
        builder: (context, state) {
          return AppGradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppCommonBar(
                title: 'Become a Brand Partner',
                showBack: true,
                onBackTap: () => Navigator.pop(context),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.receipt_long_outlined),
                    tooltip: 'My Applications',
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.brandPartnerApplications),
                  ),
                ],
              ),
              body: BrandPartnerStepBody(
                formKey: _formKey, state: state,
                companyCtrl: _companyCtrl, brandCtrl: _brandCtrl, contactCtrl: _contactCtrl,
                emailCtrl: _emailCtrl, phoneCtrl: _phoneCtrl, titleCtrl: _titleCtrl,
                descCtrl: _descCtrl, webCtrl: _webCtrl, logoPath: _logoPath, bannerPath: _bannerPath,
                onLogoPicked: (p) => setState(() => _logoPath = p),
                onBannerPicked: (p) => setState(() => _bannerPath = p),
                onSubmit: () => _submitForm(state),
              ),
            ),
          );
        },
      ),
    );
  }
}
