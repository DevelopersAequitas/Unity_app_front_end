import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/razorpay_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/gst_prompt_sheet.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import '../widgets/brand_partner_status_card.dart';
import 'advertiser_dashboard_screen.dart';
import 'brand_partner_success_screen.dart';

class BrandPartnerSubmittedScreen extends StatelessWidget {
  final BrandPartnerApplicationEntity application;
  final AdvertiserPackageEntity? package;
  final bool autoOpenPayment;

  const BrandPartnerSubmittedScreen({
    super.key,
    required this.application,
    this.package,
    this.autoOpenPayment = false,
  });

  @override
  Widget build(BuildContext context) {
    BrandPartnerBloc? bloc;
    try {
      bloc = context.read<BrandPartnerBloc>();
    } catch (_) {}

    if (bloc != null && !bloc.isClosed) {
      return _BrandPartnerSubmittedView(
        application: application,
        package: package,
        autoOpenPayment: autoOpenPayment,
      );
    }

    return BlocProvider<BrandPartnerBloc>(
      create: (_) => AppDependencies.brandPartnerBloc,
      child: _BrandPartnerSubmittedView(
        application: application,
        package: package,
        autoOpenPayment: autoOpenPayment,
      ),
    );
  }
}

class _BrandPartnerSubmittedView extends StatefulWidget {
  final BrandPartnerApplicationEntity application;
  final AdvertiserPackageEntity? package;
  final bool autoOpenPayment;

  const _BrandPartnerSubmittedView({
    required this.application,
    this.package,
    this.autoOpenPayment = false,
  });

  @override
  State<_BrandPartnerSubmittedView> createState() =>
      _BrandPartnerSubmittedViewState();
}

class _BrandPartnerSubmittedViewState
    extends State<_BrandPartnerSubmittedView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkStatus();
    if (widget.autoOpenPayment && !widget.application.isLive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bloc = context.read<BrandPartnerBloc>();
        if (!bloc.isClosed) {
          bloc.add(BrandPartnerPaymentOrderRequested(widget.application.id));
        }
      });
    }
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      final bloc = context.read<BrandPartnerBloc>();
      if (bloc.isClosed) {
        _timer?.cancel();
        return;
      }
      final s = bloc.state;
      final a = s.application ?? widget.application;
      if (a.isLive || s.status == BrandPartnerStatus.paymentSuccess) {
        _timer?.cancel();
        _timer = null;
      } else {
        _checkStatus();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    if (!mounted) return;
    final bloc = context.read<BrandPartnerBloc>();
    if (bloc.isClosed) {
      _timer?.cancel();
      return;
    }
    bloc.add(BrandPartnerStatusCheckRequested(widget.application.id));
    await Future.delayed(const Duration(milliseconds: 600));
  }

  void _openRazorpay(BrandPartnerState state) {
    final o = state.paymentOrder;
    if (o == null || o.orderId.isEmpty) {
      AppSnackBar.showError(
        context,
        'Unable to create payment order. Please try again.',
      );
      return;
    }
    RazorpayService.instance.openCheckout(
      key: o.keyId,
      amount: o.amount,
      name: o.companyName,
      description: o.description,
      orderId: o.orderId,
      prefillName: o.prefillName,
      prefillEmail: o.prefillEmail,
      prefillContact: o.prefillContact,
      onSuccess: (r) => context.read<BrandPartnerBloc>().add(
        BrandPartnerPaymentVerifyRequested(
          paymentId: o.paymentId,
          razorpayOrderId: r.orderId ?? o.orderId,
          razorpayPaymentId: r.paymentId ?? '',
          razorpaySignature: r.signature ?? '',
        ),
      ),
      onError: (r) =>
          AppSnackBar.showError(context, 'Payment failed: ${r.message}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return AppGradientBackground(
      child: Scaffold(
        appBar: AppCommonBar(
          title: 'Brand Application Status',
          showBack: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.receipt_long_rounded, size: 22),
              tooltip: 'All Applications',
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.brandPartnerApplications,
              ),
            ),
          ],
        ),
        body: BlocConsumer<BrandPartnerBloc, BrandPartnerState>(
          listenWhen: (p, c) =>
              p.status != c.status || p.errorMessage != c.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackBar.showError(context, state.errorMessage!);
            }
            if (state.status == BrandPartnerStatus.applicationApproved) {
              _timer?.cancel();
              _timer = null;
              AppSnackBar.showSuccess(
                context,
                'Application confirmed! Please complete payment.',
              );
            } else if (state.status == BrandPartnerStatus.paymentSuccess) {
              _timer?.cancel();
              _timer = null;
              if (state.paymentResult != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BrandPartnerSuccessScreen(
                      result: state.paymentResult!,
                      application: state.application ?? widget.application,
                    ),
                  ),
                );
              }
            } else if (state.status == BrandPartnerStatus.orderCreated &&
                state.paymentOrder != null) {
              _openRazorpay(state);
            }
          },
          builder: (context, state) {
            final app = state.application ?? widget.application;
            final isLive = app.isLive;
            final isPaidPendingPublish =
                app.isPaidPendingPublish ||
                state.status == BrandPartnerStatus.paymentSuccess;
            final isPaymentPending = app.isPaymentPending;
            final pkg = state.selectedPackage ?? widget.package;

            final headerColor = isLive
                ? AppColor.success
                : (isPaidPendingPublish
                      ? const Color(0xFF10B981)
                      : AppColor.primaryBlue);
            final headerIcon = isLive
                ? Icons.verified_rounded
                : (isPaidPendingPublish
                      ? Icons.schedule_rounded
                      : Icons.payment_rounded);
            final headerTitle = isLive
                ? 'Partnership Active & Live!'
                : (isPaidPendingPublish
                      ? 'Payment Successful!'
                      : 'Complete Your Payment');
            final headerSubtitle = isLive
                ? 'Your brand partnership is published and live on Peers Global Unity.'
                : (isPaidPendingPublish
                      ? 'Your Brand Partner profile has been sent to the Admin team for approval and will be published according to your selected start date.'
                      : 'Your application has been submitted. Please proceed with payment below to activate your campaign.');

            return RefreshIndicator(
              color: AppColor.primaryBlue,
              backgroundColor: isDark
                  ? AppColor.darkSurface
                  : AppColor.lightSurface,
              onRefresh: _checkStatus,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: headerColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(headerIcon, size: 40, color: headerColor),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      headerTitle,
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      headerSubtitle,
                      style: AppTypography.bodySmall.copyWith(color: textSec),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    BrandPartnerStatusCard(application: app, package: pkg),
                    const SizedBox(height: 24),
                    if (isLive)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColor.darkBorder
                                      : AppColor.lightBorder,
                                ),
                              ),
                              onPressed: () => Navigator.of(
                                context,
                              ).popUntil((r) => r.isFirst),
                              child: Text(
                                'Return Home',
                                style: AppTypography.labelMedium.copyWith(
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.success,
                                elevation: 0,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: Text(
                                'View Analytics',
                                style: AppTypography.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdvertiserDashboardScreen(
                                    application: app,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else if (isPaidPendingPublish)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColor.darkBorder
                                      : AppColor.lightBorder,
                                ),
                              ),
                              onPressed: () => Navigator.of(
                                context,
                              ).popUntil((r) => r.isFirst),
                              child: Text(
                                'Return Home',
                                style: AppTypography.labelMedium.copyWith(
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                elevation: 0,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(
                                Icons.schedule_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: Text(
                                'Scheduled',
                                style: AppTypography.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onPressed: _checkStatus,
                            ),
                          ),
                        ],
                      )
                    else if (isPaymentPending)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColor.darkBorder
                                      : AppColor.lightBorder,
                                ),
                              ),
                              onPressed: () => Navigator.of(
                                context,
                              ).popUntil((r) => r.isFirst),
                              child: Text(
                                'Return Home',
                                style: AppTypography.labelMedium.copyWith(
                                  color: isDark
                                      ? AppColor.darkTextPrimary
                                      : AppColor.lightTextPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primaryBlue,
                                elevation: 0,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed:
                                  (state.status ==
                                          BrandPartnerStatus.creatingOrder ||
                                      state.status ==
                                          BrandPartnerStatus.verifyingPayment)
                                  ? null
                                  : () {
                                      GstPromptSheet.ensureGstNumber(
                                        context,
                                        onProceed: (_) {
                                          if (!mounted) return;
                                          context.read<BrandPartnerBloc>().add(
                                            BrandPartnerPaymentOrderRequested(
                                              app.id,
                                            ),
                                          );
                                        },
                                      );
                                    },
                              child:
                                  (state.status ==
                                          BrandPartnerStatus.creatingOrder ||
                                      state.status ==
                                          BrandPartnerStatus.verifyingPayment)
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      pkg != null
                                          ? 'Activate • Pay ₹${pkg.price.toInt()}'
                                          : (app.price != null
                                                ? 'Activate • Pay ₹${app.price!.toInt()}'
                                                : 'Pay & Activate'),
                                      style: AppTypography.labelMedium.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      )
                    else
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryBlue,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _checkStatus,
                        child: Text(
                          'Check Status Now',
                          style: AppTypography.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      icon: const Icon(
                        Icons.receipt_long_rounded,
                        size: 18,
                        color: AppColor.primaryBlue,
                      ),
                      label: Text(
                        'View All Applications',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColor.primaryBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.brandPartnerApplications,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
