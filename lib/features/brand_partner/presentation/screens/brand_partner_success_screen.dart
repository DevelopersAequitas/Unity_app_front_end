import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../domain/entities/advertiser_payment_result_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';

class BrandPartnerSuccessScreen extends StatelessWidget {
  final AdvertiserPaymentResultEntity? result;
  final BrandPartnerApplicationEntity? application;
  final String? applicationStatusOverride;
  final String? reviewStatusOverride;
  final String? campaignActivationOverride;

  const BrandPartnerSuccessScreen({
    super.key,
    this.result,
    this.application,
    this.applicationStatusOverride,
    this.reviewStatusOverride,
    this.campaignActivationOverride,
  });

  String _resolveApplicationStatus() {
    if (applicationStatusOverride != null &&
        applicationStatusOverride!.isNotEmpty) {
      return applicationStatusOverride!;
    }
    if (application != null) {
      if (application!.isLive) return 'ACTIVE';
      if (application!.isPaid) return 'CONFIRMED';
      if (application!.status.isNotEmpty) {
        return application!.status.toUpperCase();
      }
    }
    if (result != null) return 'CONFIRMED';
    return 'SUBMITTED';
  }

  String _resolveReviewStatus() {
    if (reviewStatusOverride != null && reviewStatusOverride!.isNotEmpty) {
      return reviewStatusOverride!;
    }
    if (result != null) {
      final pub = result!.publicationStatus.toLowerCase();
      if (pub.contains('published')) return 'PUBLISHED';
      if (pub.contains('pending')) return 'PENDING REVIEW';
      return result!.publicationStatus.replaceAll('_', ' ').toUpperCase();
    }
    if (application != null) {
      if (application!.isLive) return 'APPROVED & LIVE';
      if (application!.publicationStatus != null &&
          application!.publicationStatus!.isNotEmpty) {
        final pub = application!.publicationStatus!.toLowerCase();
        if (pub.contains('pending')) return 'PENDING REVIEW';
        if (pub.contains('published')) return 'PUBLISHED';
        return application!.publicationStatus!
            .replaceAll('_', ' ')
            .toUpperCase();
      }
    }
    return 'PENDING REVIEW';
  }

  String _resolveCampaignActivation() {
    if (campaignActivationOverride != null &&
        campaignActivationOverride!.isNotEmpty) {
      return campaignActivationOverride!;
    }
    final startDate = result?.validFrom ?? application?.startDate;
    if (startDate != null && startDate.isNotEmpty) {
      final dateStr = startDate.split('T').first;
      return 'STARTS $dateStr';
    }
    return 'AFTER APPROVAL';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : const Color(0xFF64748B);

    final appStatus = _resolveApplicationStatus();
    final reviewStatus = _resolveReviewStatus();
    final campaignActivation = _resolveCampaignActivation();

    final isReviewApproved =
        reviewStatus.contains('PUBLISHED') || reviewStatus.contains('APPROVED');
    final isActivationScheduled =
        campaignActivation.startsWith('STARTS') ||
        campaignActivation.contains('ACTIVE');

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),
                      // Top Brand Logo & Header
                      Image.asset(
                        'assets/logo/peers_global_logo.png',
                        height: 48,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'PEERS GLOBAL',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.2,
                          color: isDark
                              ? AppColor.darkTextSecondary
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Community of Collaboration',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColor.darkTextSecondary
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Green Circular Checkmark
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFBBF7D0),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 36,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Thank you Title
                      Text(
                        'Thank You for Your Application!',
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : const Color(0xFF0F172A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      Text(
                        'Your Brand Partnership request has been successfully submitted.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: textSec,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // What Happens Next Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColor.primaryBlue.withValues(alpha: 0.12)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColor.primaryBlue.withValues(alpha: 0.3)
                                : const Color(0xFFDBEAFE),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 19,
                                  color: Color(0xFF2563EB),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'What Happens Next?',
                                  style: AppTypography.titleSmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: isDark
                                        ? AppColor.darkTextPrimary
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Our Peers Global team will review your application and connect with you personally over a phone call or email.\n\nWe will discuss your advertising requirements, campaign details and next steps to get your brand featured.',
                              style: AppTypography.bodySmall.copyWith(
                                color: isDark
                                    ? AppColor.darkTextSecondary
                                    : const Color(0xFF334155),
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Status Information Card (Fully Dynamic)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? AppColor.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColor.darkBorder
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          children: [
                            _StatusRow(
                              label: 'Application Status',
                              value: appStatus,
                              valueColor: const Color(0xFF10B981),
                            ),
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: isDark
                                  ? AppColor.darkBorder
                                  : const Color(0xFFF1F5F9),
                            ),
                            if (result != null ||
                                (application != null &&
                                    application!.isPaid)) ...[
                              _StatusRow(
                                label: 'Payment Status',
                                value: result?.paymentStatus.toUpperCase() ??
                                    'PAID',
                                valueColor: const Color(0xFF10B981),
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: isDark
                                    ? AppColor.darkBorder
                                    : const Color(0xFFF1F5F9),
                              ),
                            ],
                            _StatusRow(
                              label: 'Review Status',
                              value: reviewStatus,
                              valueColor: isReviewApproved
                                  ? const Color(0xFF10B981)
                                  : (isDark
                                      ? AppColor.darkTextPrimary
                                      : const Color(0xFF0F172A)),
                            ),
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: isDark
                                  ? AppColor.darkBorder
                                  : const Color(0xFFF1F5F9),
                            ),
                            _StatusRow(
                              label: 'Campaign Activation',
                              value: campaignActivation,
                              valueColor: isActivationScheduled
                                  ? const Color(0xFF10B981)
                                  : (isDark
                                      ? AppColor.darkTextPrimary
                                      : const Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Marketing / Value Pitch
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Brand. More Visibility. More Opportunities.',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isDark
                                  ? AppColor.darkTextPrimary
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your brand could reach entrepreneurs and business owners across the Peers Global Unity App and Peers Global website through our Brand Partnership programme.',
                            style: AppTypography.bodySmall.copyWith(
                              color: textSec,
                              fontSize: 12.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Bottom Sticky Pill Button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                    child: const Text(
                      'Done & Return to Home →',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatusRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColor.darkTextSecondary
                  : const Color(0xFF64748B),
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
