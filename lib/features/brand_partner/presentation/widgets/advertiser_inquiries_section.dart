import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/brand_partner_inquiry_entity.dart';

class AdvertiserInquiriesSection extends StatelessWidget {
  final List<BrandPartnerInquiryEntity>? inquiries;
  final int totalCallbackRequests;

  const AdvertiserInquiriesSection({
    super.key,
    this.inquiries,
    required this.totalCallbackRequests,
  });

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays == 1) return 'Yesterday';
      if (diff.inDays < 7) return '${diff.inDays}d ago';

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
      final month = months[dt.month - 1];
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.day} $month ${dt.year}, $hour:$minute $amPm';
    } catch (_) {
      return raw;
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'P';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  Future<void> _makeCall(BuildContext context, String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.isEmpty) {
      AppSnackBar.showError(context, 'Phone number not available');
      return;
    }
    final uri = Uri(scheme: 'tel', path: clean);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showError(context, 'Could not initiate call');
      }
    }
  }

  Future<void> _openMessage(BuildContext context, String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.isEmpty) {
      AppSnackBar.showError(context, 'Phone number not available');
      return;
    }
    final waUri = Uri.parse('https://wa.me/$clean');
    final smsUri = Uri(scheme: 'sms', path: clean);
    try {
      if (await canLaunchUrl(waUri)) {
        await launchUrl(waUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      try {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showError(context, 'Could not open messaging app');
        }
      }
    }
  }

  Future<void> _sendEmail(
    BuildContext context,
    String email,
    String name,
  ) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      AppSnackBar.showError(context, 'Email address not available');
      return;
    }
    final uri = Uri(
      scheme: 'mailto',
      path: trimmed,
      queryParameters: {
        'subject': 'Regarding your callback request on Peers Global Unity',
      },
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showError(context, 'Could not open email client');
      }
    }
  }

  void _copy(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AppSnackBar.showSuccess(context, '$label copied to clipboard');
  }

  Widget _buildActionButton({
    required BuildContext context,
    required Widget leading,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    final btnBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final btnBorder = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final textColor = isDark
        ? AppColor.darkTextPrimary
        : const Color(0xFF0F172A);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
            decoration: BoxDecoration(
              color: btnBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: btnBorder),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                leading,
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final inqList = inquiries ?? const [];
    final displayCount = inqList.isNotEmpty
        ? inqList.length
        : totalCallbackRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Callback Leads & Inquiries',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (displayCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$displayCount',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColor.primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Case 1: Inquiries list is available from backend
        if (inqList.isNotEmpty) ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: inqList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final inquiry = inqList[index];
              final initials = _getInitials(inquiry.name);
              final formattedDate = _formatDate(inquiry.createdAt);

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Member Profile Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Initials Avatar
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initials,
                            style: AppTypography.labelMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Name and Date
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                inquiry.name.isNotEmpty
                                    ? inquiry.name
                                    : 'Peers Member',
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (formattedDate.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  formattedDate,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: textSec,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            (inquiry.status ?? 'New').toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF059669),
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Requirement / Message Quote Box
                    if (inquiry.message.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B).withValues(alpha: 0.5)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 13,
                                  color: textSec,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Requirement / Message',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: textSec,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              inquiry.message,
                              style: AppTypography.bodySmall.copyWith(
                                height: 1.35,
                                color: isDark
                                    ? AppColor.darkTextPrimary
                                    : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Contact Details
                    Row(
                      children: [
                        if (inquiry.phone.isNotEmpty) ...[
                          Icon(Icons.phone_rounded, size: 13, color: textSec),
                          const SizedBox(width: 4),
                          Expanded(
                            child: GestureDetector(
                              onLongPress: () =>
                                  _copy(context, inquiry.phone, 'Phone number'),
                              child: Text(
                                inquiry.phone,
                                style: AppTypography.bodySmall.copyWith(
                                  color: textSec,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        if (inquiry.email.isNotEmpty) ...[
                          // const SizedBox(width: 10),
                          Icon(
                            Icons.mail_outline_rounded,
                            size: 13,
                            color: textSec,
                          ),
                          // const SizedBox(width: 4),
                          Expanded(
                            child: GestureDetector(
                              onLongPress: () => _copy(
                                context,
                                inquiry.email,
                                'Email address',
                              ),
                              child: Text(
                                inquiry.email,
                                style: AppTypography.bodySmall.copyWith(
                                  color: textSec,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Quick Action Buttons (Call, Msg, Mail with Color Logos)
                    Row(
                      children: [
                        if (inquiry.phone.isNotEmpty) ...[
                          _buildActionButton(
                            context: context,
                            leading: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.phone_rounded,
                                size: 11.5,
                                color: Colors.white,
                              ),
                            ),
                            label: 'Call',
                            onTap: () => _makeCall(context, inquiry.phone),
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            context: context,
                            leading: Image.asset(
                              'assets/images/whatsapp.png',
                              width: 20,
                              height: 20,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF25D366),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.chat_bubble_rounded,
                                  size: 11.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            label: 'Msg',
                            onTap: () => _openMessage(context, inquiry.phone),
                            isDark: isDark,
                          ),
                        ],
                        if (inquiry.email.isNotEmpty) ...[
                          if (inquiry.phone.isNotEmpty)
                            const SizedBox(width: 8),
                          _buildActionButton(
                            context: context,
                            leading: Image.asset(
                              'assets/images/gmail.png',
                              width: 20,
                              height: 20,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEA4335),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.mail_rounded,
                                  size: 11.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            label: 'Mail',
                            onTap: () => _sendEmail(
                              context,
                              inquiry.email,
                              inquiry.name,
                            ),
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ]
        // Case 2: Inquiries count > 0, but backend delivered them to email inbox directly
        else if (totalCallbackRequests > 0) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_rounded,
                        size: 20,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$totalCallbackRequests Inquiries Delivered to Email',
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColor.darkTextPrimary
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Instant lead alert dispatched',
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
                const SizedBox(height: 12),
                Text(
                  'Every time a member requests a callback, their name, phone number, email, and requirements are immediately sent to your registered Brand Partner email with direct Reply-To support.',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSec,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B).withValues(alpha: 0.5)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: AppColor.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Check your email inbox or spam folder for instant callback notifications.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11,
                            color: textSec,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]
        // Case 3: Zero callback requests yet
        else ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: textSec.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.phone_callback_rounded,
                    size: 24,
                    color: textSec,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No Callback Inquiries Yet',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'When interested peers browse your brand partner profile and tap "Request Callback", their lead details will appear right here and be sent to your email.',
                  style: AppTypography.bodySmall.copyWith(
                    color: textSec,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
