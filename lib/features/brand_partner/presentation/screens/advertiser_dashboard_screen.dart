import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/gst_prompt_sheet.dart';
import '../../domain/entities/advertiser_dashboard_entity.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import '../widgets/advertiser_campaign_card.dart';
import '../widgets/advertiser_extend_sheet.dart';
import '../widgets/advertiser_inquiries_section.dart';
import '../widgets/advertiser_kpi_grid.dart';

class AdvertiserDashboardScreen extends StatefulWidget {
  final BrandPartnerApplicationEntity? application;

  const AdvertiserDashboardScreen({super.key, this.application});

  @override
  State<AdvertiserDashboardScreen> createState() =>
      _AdvertiserDashboardScreenState();
}

class _AdvertiserDashboardScreenState extends State<AdvertiserDashboardScreen> {
  AdvertiserDashboardEntity? _dashboard;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final useCase = AppDependencies.instance.getAdvertiserDashboardUseCase;
      final data = await useCase();
      if (mounted) setState(() => _dashboard = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleExtend(AdvertiserPackageEntity pkg) async {
    final partner = _dashboard?.findPartnerForApplication(
      widget.application?.id,
    );
    final partnerId =
        partner?.brandPartnerId ??
        (_dashboard?.partners.isNotEmpty ?? false
            ? _dashboard!.partners.first.brandPartnerId
            : null);
    final appId =
        widget.application?.id ??
        partner?.applicationId ??
        (_dashboard?.partners.isNotEmpty ?? false
            ? _dashboard!.partners.first.applicationId
            : null);
    final subId = widget.application?.subscriptionId ?? partner?.subscriptionId;

    if ((partnerId == null || partnerId.isEmpty) &&
        (subId == null || subId.isEmpty) &&
        (appId == null || appId.isEmpty)) {
      AppSnackBar.showError(context, 'Unable to locate campaign reference.');
      return;
    }

    final gstResult = await GstPromptSheet.ensureBeforePayment(
      context,
      amount: pkg.price,
    );
    if (!gstResult.proceed || !mounted) return;

    setState(() => _isLoading = true);
    try {
      final order = await AppDependencies.instance
          .extendAdvertiserSubscriptionUseCase(
            packageId: pkg.id,
            durationMonths: pkg.durationMonths,
            partnerId: partnerId,
            subscriptionId: subId,
            applicationId: appId,
          );
      if (!mounted) return;
      setState(() => _isLoading = false);

      RazorpayService.instance.openCheckout(
        key: order.keyId,
        amount: order.amount,
        name: order.companyName,
        description: 'Extend: ${pkg.name}',
        orderId: order.orderId,
        prefillName: order.prefillName,
        prefillEmail: order.prefillEmail,
        prefillContact: order.prefillContact,
        onSuccess: (r) async {
          AppSnackBar.showInfo(context, 'Verifying extension payment...');
          try {
            await AppDependencies.instance.verifyAdvertiserPaymentUseCase(
              paymentId: order.paymentId,
              razorpayOrderId: r.orderId ?? order.orderId,
              razorpayPaymentId: r.paymentId ?? '',
              razorpaySignature: r.signature ?? '',
            );
            if (mounted)
              AppSnackBar.showSuccess(
                context,
                'Campaign extended successfully!',
              );
          } catch (_) {
            if (mounted)
              AppSnackBar.showInfo(
                context,
                'Payment captured. Refreshing dashboard...',
              );
          }
          _loadDashboard();
        },
        onError: (r) =>
            AppSnackBar.showError(context, 'Payment cancelled: ${r.message}'),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.showError(
          context,
          'Could not initiate extension order: $e',
        );
      }
    }
  }

  int _calculateDaysRemaining(String? validTo) {
    if (validTo == null || validTo.isEmpty) return 0;
    try {
      final diff = DateTime.parse(validTo).difference(DateTime.now()).inDays;
      return diff > 0 ? diff : 0;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final partner = _dashboard?.findPartnerForApplication(
      widget.application?.id,
    );
    final brandName =
        partner?.brandName ??
        widget.application?.brandName ??
        widget.application?.companyName ??
        _dashboard?.brandName ??
        'Brand Partner';
    final impressions = partner?.totalViews ?? _dashboard?.impressions ?? 0;
    final clicks = partner?.totalClicks ?? _dashboard?.clicks ?? 0;
    final uniqueReach = partner?.uniqueViews ?? _dashboard?.uniqueReach ?? 0;
    final ctr = partner?.ctrPercent ?? _dashboard?.ctrPercentage ?? 0.0;
    final callbackRequests =
        partner?.callbackRequests ?? _dashboard?.callbackRequests ?? 0;
    final validTo = partner?.validTo ?? _dashboard?.validTo;
    final daysLeft = _calculateDaysRemaining(validTo);

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'Brand Analytics',
          showBack: true,
          onBackTap: () => Navigator.pop(context),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              onPressed: _loadDashboard,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColor.primaryBlue),
              )
            : (_error != null && _dashboard == null)
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: textSec,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: AppTypography.bodySmall.copyWith(color: textSec),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _loadDashboard,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                color: AppColor.primaryBlue,
                onRefresh: _loadDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AdvertiserCampaignCard(
                        brandName: brandName,
                        packageName: widget.application?.packageName,
                        validFrom: partner?.validFrom ?? _dashboard?.validFrom,
                        validTo: validTo,
                        daysLeft: daysLeft,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Campaign Performance',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AdvertiserKpiGrid(
                        impressions: impressions,
                        clicks: clicks,
                        uniqueReach: uniqueReach,
                        ctrPercentage: ctr,
                        callbackRequests: callbackRequests,
                      ),
                      const SizedBox(height: 24),
                      AdvertiserInquiriesSection(
                        inquiries: partner?.safeInquiries.isNotEmpty == true
                            ? partner!.safeInquiries
                            : (_dashboard?.safeInquiries ?? const []),
                        totalCallbackRequests: callbackRequests,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(
                          Icons.autorenew_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: Text(
                          'Extend Campaign',
                          style: AppTypography.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryBlue,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => AdvertiserExtendSheet.show(
                          context,
                          brandName: brandName,
                          validTo: validTo,
                          onPackageSelected: _handleExtend,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
