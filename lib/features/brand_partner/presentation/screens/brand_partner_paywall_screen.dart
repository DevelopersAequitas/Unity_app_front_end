import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import '../models/brand_partner_form_data.dart';
import 'brand_partner_submitted_screen.dart';

/// Single-view Brand Partner Plan Selection Screen.
/// Designed according to Senior B2B UI Standards:
/// - Fits in one view without unnecessary scrolling.
/// - Strict typography weight cap (w500 max).
/// - 4px grid spacing discipline.
/// - User-friendly wording instead of raw API titles.
class BrandPartnerPaywallScreen extends StatefulWidget {
  final BrandPartnerFormData formData;

  const BrandPartnerPaywallScreen({super.key, required this.formData});

  @override
  State<BrandPartnerPaywallScreen> createState() =>
      _BrandPartnerPaywallScreenState();
}

class _BrandPartnerPaywallScreenState extends State<BrandPartnerPaywallScreen> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<BrandPartnerBloc>();
    if (bloc.state.packages.isEmpty) {
      bloc.add(const BrandPartnerPackagesFetchRequested());
    }
  }

  void _submitApplication(AdvertiserPackageEntity package) {
    final now = DateTime.now();
    final payload = {
      'package_id': package.id,
      'company_name': widget.formData.companyName,
      'brand_name': widget.formData.brandName,
      'contact_person_name': widget.formData.contactPersonName,
      'email': widget.formData.email,
      'mobile_number': widget.formData.mobileNumber,
      'website_url': widget.formData.websiteUrl,
      'campaign_title': widget.formData.campaignTitle,
      'campaign_description': widget.formData.campaignDescription,
      'requested_start_date': now.toIso8601String().split('T').first,
      'requested_end_date': now
          .add(Duration(days: package.durationMonths * 30))
          .toIso8601String()
          .split('T')
          .first,
      'source': 'website',
    };

    debugPrint(
      '📋 [BRAND_PARTNER_PAYWALL] Submitting plan: ${package.name} (id: ${package.id})',
    );
    context.read<BrandPartnerBloc>().add(
      BrandPartnerApplicationSubmitted(
        data: payload,
        logoPath: widget.formData.logoPath,
        bannerPath: widget.formData.bannerPath,
      ),
    );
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

    return BlocListener<BrandPartnerBloc, BrandPartnerState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.errorMessage != curr.errorMessage,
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
      child: BlocBuilder<BrandPartnerBloc, BrandPartnerState>(
        builder: (context, state) {
          final packages = state.packages;
          final selectedPackage =
              state.selectedPackage ??
              (packages.isNotEmpty ? packages.first : null);
          final isSubmitting =
              state.status == BrandPartnerStatus.submittingApplication;

          return AppGradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppCommonBar(
                title: 'Choose Partnership Plan',
                showBack: true,
                onBackTap: () => Navigator.pop(context),
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Compact Brand Summary Row
                            _buildBrandSummaryBar(
                              context,
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            const SizedBox(height: 12),

                            // 2. Plan Duration Section Header
                            Text(
                              'Select Plan Duration',
                              style: AppTypography.titleMedium.copyWith(
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 3. Compact Horizontal Plan Selector Cards (Single View)
                            _buildPlanSelector(
                              context,
                              packages: packages,
                              selectedPackage: selectedPackage,
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            const SizedBox(height: 12),

                            // 4. Compact Selected Plan Deliverables Card
                            _buildDeliverablesCard(
                              context,
                              selectedPackage: selectedPackage,
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            const SizedBox(height: 12),

                            // 5. Friendly Trust Notice
                            _buildTrustNotice(
                              context,
                              isDark: isDark,
                              borderColor: borderColor,
                              textSecondary: textSecondary,
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),

                    // 6. Sticky Bottom Action Bar
                    _buildBottomBar(
                      context,
                      selectedPackage: selectedPackage,
                      isSubmitting: isSubmitting,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandSummaryBar(
    BuildContext context, {
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final displayName = widget.formData.brandName.trim().isNotEmpty
        ? widget.formData.brandName.trim()
        : widget.formData.companyName.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColor.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: AppColor.primaryBlue,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Text(
                  'Applying for: ',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Flexible(
                  child: Text(
                    displayName.isNotEmpty ? displayName : 'Brand Partnership',
                    style: AppTypography.bodySmall.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                'Edit',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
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
    required bool isDark,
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
                              fontWeight: FontWeight.w500,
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
                      fontWeight: FontWeight.w500,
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
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final friendlyName = selectedPackage != null
        ? _friendlyPlanName(selectedPackage)
        : 'Selected Plan';

    final deliverables = [
      'Prime featured banner placement on Home & Shorts feeds',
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
                  fontWeight: FontWeight.w500,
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

  Widget _buildTrustNotice(
    BuildContext context, {
    required bool isDark,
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
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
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
                  fontWeight: FontWeight.w500,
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
            onPressed: (selectedPackage != null && !isSubmitting)
                ? () => _submitApplication(selectedPackage)
                : null,
          ),
        ],
      ),
    );
  }
}
