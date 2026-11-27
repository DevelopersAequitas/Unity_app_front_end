import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import '../widgets/brand_partner_asset_picker.dart';
import '../widgets/brand_partner_campaign_form.dart';
import '../widgets/brand_partner_company_form.dart';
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
  State<_BecomeBrandPartnerView> createState() =>
      _BecomeBrandPartnerViewState();
}

class _BecomeBrandPartnerViewState extends State<_BecomeBrandPartnerView> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _webCtrl = TextEditingController();

  String? _logoPath;
  String? _bannerPath;
  DateTime _startDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<BrandPartnerBloc>().add(
      const BrandPartnerPackagesFetchRequested(),
    );
    final profile = context.read<ProfileBloc>().state.profile;
    if (profile != null) {
      _prefill(profile);
    } else {
      context.read<ProfileBloc>().add(const ProfileFetchRequested());
      _prefillFromCache();
    }
  }

  void _prefill(ProfileEntity p) {
    if (_companyCtrl.text.isEmpty && p.companyName != null) {
      _companyCtrl.text = p.companyName!;
    }
    if (_brandCtrl.text.isEmpty) _brandCtrl.text = p.companyName ?? '';
    if (_contactCtrl.text.isEmpty && p.displayName.isNotEmpty) {
      _contactCtrl.text = p.displayName;
    }
    if (_emailCtrl.text.isEmpty && p.email != null) _emailCtrl.text = p.email!;
    if (_webCtrl.text.isEmpty && p.businessWebsite != null) {
      _webCtrl.text = p.businessWebsite!;
    }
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
    return d.length > 10 && d.startsWith('0')
        ? d.substring(1)
        : (d.length >= 10 ? d.substring(d.length - 10) : raw.trim());
  }

  @override
  void dispose() {
    for (final c in [
      _companyCtrl,
      _brandCtrl,
      _contactCtrl,
      _emailCtrl,
      _phoneCtrl,
      _titleCtrl,
      _descCtrl,
      _webCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static DateTime _calculateEndDate(DateTime start, int months) {
    var y = start.year;
    var m = start.month + months;
    while (m > 12) {
      y += 1;
      m -= 12;
    }
    final maxDays = DateUtils.getDaysInMonth(y, m);
    final d = start.day > maxDays ? maxDays : start.day;
    return DateTime(y, m, d);
  }

  static String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String _friendlyPlanName(AdvertiserPackageEntity pkg) {
    final m = pkg.durationMonths;
    if (m == 1) return '1 Month Plan';
    if (m == 3) return '3 Months Plan';
    if (m == 6) return '6 Months Plan';
    if (m == 12) return '1 Year Plan';
    return '$m Months Plan';
  }

  static String? _friendlyBadge(AdvertiserPackageEntity pkg) {
    if (pkg.durationMonths == 3) return 'Popular';
    if (pkg.durationMonths >= 6) return 'Best Value';
    return null;
  }

  Future<void> _pickStartDate() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate.isBefore(now) ? now : _startDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }

    if (mounted) {
      FocusScope.of(context).unfocus();
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _submitApplication(AdvertiserPackageEntity selectedPackage) {
    if (!_formKey.currentState!.validate()) return;

    final endDate = _calculateEndDate(
      _startDate,
      selectedPackage.durationMonths,
    );
    final payload = {
      'package_id': selectedPackage.id,
      'company_name': _companyCtrl.text.trim(),
      'brand_name': _brandCtrl.text.trim().isNotEmpty
          ? _brandCtrl.text.trim()
          : _companyCtrl.text.trim(),
      'contact_person_name': _contactCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'mobile_number': _phoneCtrl.text.trim(),
      'website_url': _webCtrl.text.trim().isNotEmpty
          ? _webCtrl.text.trim()
          : null,
      'campaign_title': _titleCtrl.text.trim(),
      'campaign_description': _descCtrl.text.trim(),
      'start_date': _startDate.toIso8601String().split('T').first,
      'requested_start_date': _startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'requested_end_date': endDate.toIso8601String().split('T').first,
      'source': 'app',
    };

    debugPrint(
      '🚀 [BRAND_PARTNER] Submitting application for plan: ${selectedPackage.name}',
    );

    context.read<BrandPartnerBloc>().add(
      BrandPartnerApplicationSubmitted(
        data: payload,
        logoPath: _logoPath,
        bannerPath: _bannerPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileBloc, ProfileState>(
          listener: (_, ps) =>
              ps.profile != null ? _prefill(ps.profile!) : null,
        ),
        BlocListener<BrandPartnerBloc, BrandPartnerState>(
          listenWhen: (p, c) =>
              p.status != c.status || p.errorMessage != c.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
              AppSnackBar.showError(context, state.errorMessage!);
            }
            if (state.status == BrandPartnerStatus.applicationSubmitted &&
                state.application != null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BrandPartnerSubmittedScreen(
                    application: state.application!,
                    package: state.selectedPackage,
                    autoOpenPayment: true,
                  ),
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<BrandPartnerBloc, BrandPartnerState>(
        builder: (context, state) {
          final packages = state.packages;
          final selectedPackage =
              state.selectedPackage ??
              (packages.isNotEmpty ? packages.first : null);
          final isSubmitting =
              state.status == BrandPartnerStatus.submittingApplication;
          final endDate = selectedPackage != null
              ? _calculateEndDate(_startDate, selectedPackage.durationMonths)
              : _calculateEndDate(_startDate, 1);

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
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.brandPartnerApplications,
                    ),
                  ),
                ],
              ),
              body: Form(
                key: _formKey,
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  children: [
                    // Header Banner
                    _buildHeaderBanner(isDark: isDark, textSec: textSecondary),
                    const SizedBox(height: 16),

                    // 1. Company & Brand Form
                    BrandPartnerCompanyForm(
                      companyController: _companyCtrl,
                      brandController: _brandCtrl,
                      contactController: _contactCtrl,
                      emailController: _emailCtrl,
                      phoneController: _phoneCtrl,
                    ),
                    const SizedBox(height: 16),

                    // 2. Campaign Details Form (without static tier box)
                    BrandPartnerCampaignForm(
                      titleController: _titleCtrl,
                      descriptionController: _descCtrl,
                      websiteController: _webCtrl,
                    ),
                    const SizedBox(height: 16),

                    // 3. Brand Creatives (Moved Up)
                    BrandPartnerAssetPicker(
                      logoPath: _logoPath,
                      bannerPath: _bannerPath,
                      onLogoPicked: (p) => setState(() => _logoPath = p),
                      onBannerPicked: (p) => setState(() => _bannerPath = p),
                    ),
                    const SizedBox(height: 16),

                    // 4. Choose Partnership Plan Section Header (Below Creatives)
                    Text(
                      'Select Partnership Plan',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Plan Selector
                    _buildPlanSelector(
                      context,
                      packages: packages,
                      selectedPackage: selectedPackage,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 12),

                    // Deliverables included in selected plan
                    _buildDeliverablesCard(
                      context,
                      selectedPackage: selectedPackage,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 16),

                    // 5. Campaign Schedule (Start & End Date Picker)
                    _buildScheduleCard(
                      context,
                      startDate: _startDate,
                      endDate: endDate,
                      package: selectedPackage,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onPickStartDate: _pickStartDate,
                    ),
                    const SizedBox(height: 16),

                    // 6. Instant Trust Notice
                    _buildTrustNotice(
                      context,
                      borderColor: borderColor,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              bottomNavigationBar: _buildBottomBar(
                context,
                selectedPackage: selectedPackage,
                isSubmitting: isSubmitting,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                onSubmit: selectedPackage != null
                    ? () => _submitApplication(selectedPackage)
                    : () {
                        AppSnackBar.showError(
                          context,
                          'Please select a partnership plan',
                        );
                      },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderBanner({required bool isDark, required Color textSec}) {
    return Container(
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
            width: 58,
            height: 58,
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
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Choose your plan, schedule your dates, and promote your brand directly to peers.',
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
    );
  }

  Widget _buildPlanSelector(
    BuildContext context, {
    required List<AdvertiserPackageEntity> packages,
    required AdvertiserPackageEntity? selectedPackage,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    if (packages.isEmpty) {
      return Container(
        height: 104,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: packages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final pkg = packages[index];
          final isSelected = selectedPackage?.id == pkg.id;
          final badge = _friendlyBadge(pkg);
          final friendlyTitle = _friendlyPlanName(pkg);
          final perMonth = (pkg.durationMonths > 1)
              ? '₹${(pkg.price / pkg.durationMonths).toStringAsFixed(0)}/mo'
              : 'Flexible plan';

          return GestureDetector(
            onTap: () => context.read<BrandPartnerBloc>().add(
              BrandPartnerPackageSelected(pkg),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 148,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColor.primaryBlue.withValues(alpha: 0.08)
                    : surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColor.primaryBlue : borderColor,
                  width: isSelected ? 1.5 : 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColor.primaryBlue,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 16,
                        color: isSelected ? AppColor.primaryBlue : borderColor,
                      ),
                    ],
                  ),
                  Text(
                    friendlyTitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '₹${pkg.price.toStringAsFixed(0)}',
                    style: AppTypography.titleMedium.copyWith(
                      color: isSelected ? AppColor.primaryBlue : textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    perMonth,
                    style: AppTypography.labelSmall.copyWith(
                      color: textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeliverablesCard(
    BuildContext context, {
    required AdvertiserPackageEntity? selectedPackage,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final friendlyName = selectedPackage != null
        ? _friendlyPlanName(selectedPackage)
        : 'Selected Plan';

    final deliverables = [
      'Prime featured banner placement on Home',
      'Direct peer inquiries routed directly to your contact profile',
      'Official Verified Brand Partner trust badge across the platform',
      'Real-time impression, click, and interaction analytics',
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                size: 16,
                color: AppColor.primaryBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Included in $friendlyName',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...deliverables.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 14,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.bodySmall.copyWith(
                        color: textSecondary,
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(
    BuildContext context, {
    required DateTime startDate,
    required DateTime endDate,
    required AdvertiserPackageEntity? package,
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
    required VoidCallback onPickStartDate,
  }) {
    final durationMonths = package?.durationMonths ?? 1;
    final durationStr = durationMonths == 1
        ? '1 Month'
        : (durationMonths == 12 ? '1 Year' : '$durationMonths Months');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: AppColor.primaryBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Campaign Schedule',
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Duration: $durationStr',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Start Date (Interactive Picker)
              Expanded(
                child: InkWell(
                  onTap: onPickStartDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1F2937)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColor.primaryBlue.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'START DATE',
                              style: AppTypography.labelSmall.copyWith(
                                fontSize: 9.5,
                                color: textSecondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Icon(
                              Icons.edit_calendar_outlined,
                              size: 13,
                              color: AppColor.primaryBlue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(startDate),
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to schedule ahead',
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 9.5,
                            color: AppColor.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // End Date (Auto-calculated dynamically)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1F2937)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'END DATE',
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 9.5,
                              color: textSecondary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Icon(
                            Icons.lock_clock_outlined,
                            size: 13,
                            color: Color(0xFF10B981),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(endDate),
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Auto-computed ($durationStr)',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 9.5,
                          color: const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustNotice(
    BuildContext context, {
    required Color borderColor,
    required Color textSecondary,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.primaryBlue.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColor.primaryBlue.withValues(alpha: 0.12),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 16,
            color: AppColor.primaryBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Instant activation. Complete payment to secure your partnership placement. Your campaign will go live across the app shortly.',
              style: AppTypography.labelSmall.copyWith(
                color: textSecondary,
                fontWeight: FontWeight.w400,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context, {
    required AdvertiserPackageEntity? selectedPackage,
    required bool isSubmitting,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
    required VoidCallback onSubmit,
  }) {
    final friendlyPlan = selectedPackage != null
        ? _friendlyPlanName(selectedPackage)
        : 'Choose a plan';
    final priceStr = selectedPackage != null
        ? '₹${selectedPackage.price.toStringAsFixed(0)}'
        : '—';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: borderColor, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Amount',
                      style: AppTypography.labelSmall.copyWith(
                        color: textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      friendlyPlan,
                      style: AppTypography.bodySmall.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  priceStr,
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            PrimaryPillButton(
              label: selectedPackage != null
                  ? 'Proceed to Pay • $priceStr'
                  : 'Proceed to Pay',
              iconData: Icons.lock_outline_rounded,
              isLoading: isSubmitting,
              onPressed: isSubmitting ? null : onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
