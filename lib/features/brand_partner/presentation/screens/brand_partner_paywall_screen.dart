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

class BrandPartnerPaywallScreen extends StatefulWidget {
  final BrandPartnerFormData formData;

  const BrandPartnerPaywallScreen({
    super.key,
    required this.formData,
  });

  @override
  State<BrandPartnerPaywallScreen> createState() => _BrandPartnerPaywallScreenState();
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
      'requested_end_date': now.add(Duration(days: package.durationMonths * 30)).toIso8601String().split('T').first,
      'source': 'website',
    };

    debugPrint('📋 [BRAND_PARTNER_PAYWALL] Submitting application for plan: ${package.name} (id: ${package.id})');
    context.read<BrandPartnerBloc>().add(
      BrandPartnerApplicationSubmitted(
        data: payload,
        logoPath: widget.formData.logoPath,
        bannerPath: widget.formData.bannerPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return BlocListener<BrandPartnerBloc, BrandPartnerState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppSnackBar.showError(context, state.errorMessage!);
        }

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
      child: BlocBuilder<BrandPartnerBloc, BrandPartnerState>(
        builder: (context, state) {
          final packages = state.packages;
          final selectedPackage = state.selectedPackage ??
              (packages.isNotEmpty ? packages.first : null);
          final isSubmitting = state.status == BrandPartnerStatus.submittingApplication;

          return AppGradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppCommonBar(
                title: 'Select Sponsorship Plan',
                showBack: true,
                onBackTap: () => Navigator.pop(context),
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        children: [
                          _buildHeroHeader(context, isDark, textSec),
                          const SizedBox(height: 20),
                          _buildBrandRecapCard(context, isDark, textSec),
                          const SizedBox(height: 20),
                          _buildDeliverablesGrid(context, isDark, textSec),
                          const SizedBox(height: 24),
                          _buildPackagesSection(
                            context,
                            state: state,
                            packages: packages,
                            selectedPackage: selectedPackage,
                            isDark: isDark,
                            textSec: textSec,
                          ),
                          const SizedBox(height: 24),
                          _buildTrustNotice(context, isDark, textSec),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    _buildBottomBar(
                      context,
                      selectedPackage: selectedPackage,
                      isSubmitting: isSubmitting,
                      isDark: isDark,
                      textSec: textSec,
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

  Widget _buildHeroHeader(BuildContext context, bool isDark, Color textSec) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColor.primaryBlue.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Image.asset(
              'assets/images/brand_partner_3d.png',
              height: 90,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.handshake_rounded,
                size: 64,
                color: AppColor.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Amplify Your Brand Visibility',
          style: AppTypography.displayMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
            letterSpacing: -0.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Partner with Peers Unity to reach thousands of verified business leaders, decision-makers, and entrepreneurs.',
          style: AppTypography.bodySmall.copyWith(
            color: textSec,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBrandRecapCard(BuildContext context, bool isDark, Color textSec) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColor.primaryBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: AppColor.primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.formData.brandName.isNotEmpty
                      ? widget.formData.brandName
                      : widget.formData.companyName,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.formData.campaignTitle.isNotEmpty
                      ? widget.formData.campaignTitle
                      : 'Brand Partnership Application',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSec,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Edit Form',
              style: AppTypography.labelSmall.copyWith(
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliverablesGrid(BuildContext context, bool isDark, Color textSec) {
    final perks = [
      (
        icon: Icons.featured_play_list_rounded,
        title: 'Spotlight Banner',
        desc: 'Featured across Home & Shorts feeds',
      ),
      (
        icon: Icons.groups_rounded,
        title: 'Direct Peer Inquiries',
        desc: 'Direct connections with interested members',
      ),
      (
        icon: Icons.verified_rounded,
        title: 'Verified Brand Badge',
        desc: 'Distinctive trust mark on your profile',
      ),
      (
        icon: Icons.insights_rounded,
        title: 'Campaign Analytics',
        desc: 'Real-time impressions & engagement data',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Partnership Deliverables',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
          ),
          itemCount: perks.length,
          itemBuilder: (context, index) {
            final p = perks[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColor.darkSurface.withValues(alpha: 0.7)
                    : AppColor.lightSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  Icon(p.icon, size: 22, color: AppColor.primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          p.title,
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColor.darkTextPrimary
                                : AppColor.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          p.desc,
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 10,
                            color: textSec,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPackagesSection(
    BuildContext context, {
    required BrandPartnerState state,
    required List<AdvertiserPackageEntity> packages,
    required AdvertiserPackageEntity? selectedPackage,
    required bool isDark,
    required Color textSec,
  }) {
    if (state.status == BrandPartnerStatus.loadingPackages && packages.isEmpty) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(strokeWidth: 2.5, color: AppColor.primaryBlue),
            SizedBox(height: 12),
            Text('Loading sponsorship tiers...'),
          ],
        ),
      );
    }

    if (packages.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.info_outline, size: 36, color: AppColor.primaryBlue),
            const SizedBox(height: 8),
            Text(
              'No packages currently available',
              style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context
                  .read<BrandPartnerBloc>()
                  .add(const BrandPartnerPackagesFetchRequested()),
              child: const Text('Retry Fetching Packages'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Choose Sponsorship Tier',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
              ),
            ),
            Text(
              '${packages.length} Options',
              style: AppTypography.labelSmall.copyWith(
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...packages.map((pkg) {
          final isSelected = selectedPackage?.id == pkg.id;
          final isPopular = pkg.durationMonths >= 3 && pkg.durationMonths <= 6;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPackageCard(
              context,
              pkg: pkg,
              isSelected: isSelected,
              isPopular: isPopular,
              isDark: isDark,
              textSec: textSec,
              onSelect: () =>
                  context.read<BrandPartnerBloc>().add(BrandPartnerPackageSelected(pkg)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPackageCard(
    BuildContext context, {
    required AdvertiserPackageEntity pkg,
    required bool isSelected,
    required bool isPopular,
    required bool isDark,
    required Color textSec,
    required VoidCallback onSelect,
  }) {
    final border = isSelected
        ? AppColor.primaryBlue
        : (isDark ? AppColor.darkBorder : AppColor.lightBorder);
    final bg = isSelected
        ? AppColor.primaryBlue.withValues(alpha: 0.08)
        : (isDark ? AppColor.darkSurface : AppColor.lightSurface);

    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: border,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColor.primaryBlue.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        pkg.name,
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColor.primaryBlue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${pkg.durationMonths} ${pkg.durationMonths == 1 ? "Month" : "Months"}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColor.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'BEST VALUE',
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                  color: isSelected ? AppColor.primaryBlue : textSec,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹${pkg.price.toStringAsFixed(0)}',
                  style: AppTypography.displayMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                if (pkg.durationMonths > 1)
                  Text(
                    '₹${(pkg.price / pkg.durationMonths).toStringAsFixed(0)} / mo',
                    style: AppTypography.labelSmall.copyWith(
                      color: textSec,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            if (pkg.description != null && pkg.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                pkg.description!,
                style: AppTypography.bodySmall.copyWith(
                  color: textSec,
                  height: 1.3,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _buildPackageFeaturesList(pkg.features, isDark, textSec),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageFeaturesList(List<String> features, bool isDark, Color textSec) {
    final list = features.isNotEmpty
        ? features
        : [
            'Prime featured banner placement',
            'Dedicated brand partner profile showcase',
            'Priority promotion in peer networking feed',
            'Full campaign performance metrics',
          ];

    return Column(
      children: list.map((feat) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: AppColor.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  feat,
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColor.darkTextSecondary
                        : AppColor.lightTextSecondary,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrustNotice(BuildContext context, bool isDark, Color textSec) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColor.primaryBlue.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 20,
            color: AppColor.primaryBlue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your application and creative assets will be reviewed by the admin team. Once approved, you can complete the payment to go live.',
              style: AppTypography.labelSmall.copyWith(
                color: textSec,
                height: 1.3,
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
    required Color textSec,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedPackage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Payable (on approval)',
                        style: AppTypography.labelSmall.copyWith(
                          color: textSec,
                        ),
                      ),
                      Text(
                        selectedPackage.name,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${selectedPackage.price.toStringAsFixed(0)}',
                    style: AppTypography.displayMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          PrimaryPillButton(
            label: 'Submit Application & Proceed',
            iconData: Icons.check_circle_outline_rounded,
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
