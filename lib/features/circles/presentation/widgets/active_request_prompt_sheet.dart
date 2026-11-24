import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/circle_entity.dart';
import '../../domain/entities/circle_join_request_entity.dart';

class ActiveRequestPromptSheet extends StatelessWidget {
  final String categoryName;
  final CircleJoinRequestEntity? request;
  final CircleEntity? joinedCircle;
  final bool isJoined;
  final VoidCallback? onSeeRequest;
  final VoidCallback? onSubmitAgain;
  final VoidCallback? onViewCircle;

  const ActiveRequestPromptSheet({
    super.key,
    required this.categoryName,
    this.request,
    this.joinedCircle,
    this.isJoined = false,
    this.onSeeRequest,
    this.onSubmitAgain,
    this.onViewCircle,
  });

  static Future<void> show({
    required BuildContext context,
    required String categoryName,
    CircleJoinRequestEntity? request,
    CircleEntity? joinedCircle,
    bool isJoined = false,
    VoidCallback? onSeeRequest,
    VoidCallback? onSubmitAgain,
    VoidCallback? onViewCircle,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.transparent,
      isScrollControlled: true,
      builder: (context) => ActiveRequestPromptSheet(
        categoryName: categoryName,
        request: request,
        joinedCircle: joinedCircle,
        isJoined: isJoined,
        onSeeRequest: onSeeRequest,
        onSubmitAgain: onSubmitAgain,
        onViewCircle: onViewCircle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final primaryText = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final secondaryText = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final req = request;
    final isMember =
        isJoined ||
        joinedCircle != null ||
        (req != null && (req.isMember || req.isApproved || req.isPaid));
    final isPaymentRequired = !isMember && (req?.isPaymentRequired ?? false);

    // Status label & color determination
    final String status;
    final Color statusColor;
    final Color statusBgColor;

    if (isMember) {
      status = 'Joined';
      statusColor = AppColor.success;
      statusBgColor = AppColor.success.withValues(alpha: 0.12);
    } else if (isPaymentRequired) {
      status = 'Payment Pending';
      statusColor = AppColor.warning;
      statusBgColor = AppColor.warning.withValues(alpha: 0.12);
    } else {
      status = req != null && req.statusLabel.isNotEmpty
          ? req.statusLabel
          : (req?.displayStatus.isNotEmpty ?? false
                ? req!.displayStatus
                : 'Pending');
      statusColor = AppColor.primaryBlue;
      statusBgColor = AppColor.primaryBlue.withValues(alpha: 0.12);
    }

    final String headerTitle;
    final String headerSubtitle;
    final IconData headerIcon;
    final Color headerIconColor;

    if (isMember) {
      headerTitle = 'You have already joined this circle';
      headerSubtitle = 'You are an active member of this circle';
      headerIcon = Icons.check_circle_rounded;
      headerIconColor = AppColor.success;
    } else if (isPaymentRequired) {
      headerTitle = 'Payment Required';
      headerSubtitle = 'Your request is approved! Complete payment to join.';
      headerIcon = Icons.payment_rounded;
      headerIconColor = AppColor.warning;
    } else {
      headerTitle = 'Active Request Exists';
      headerSubtitle = 'You have already submitted a join request';
      headerIcon = Icons.info_outline_rounded;
      headerIconColor = AppColor.primaryBlue;
    }

    final subcategoryName = req?.level4CategoryName ?? joinedCircle?.category;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 +
            math.max(
              MediaQuery.paddingOf(context).bottom,
              MediaQuery.viewPaddingOf(context).bottom,
            ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: headerIconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(headerIcon, color: headerIconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headerTitle,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      headerSubtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColor.darkSurfaceSubtle
                  : AppColor.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                width: 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        categoryName,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: primaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isMember) ...[
                            Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: statusColor,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            status,
                            style: AppTypography.labelSmall.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (subcategoryName != null &&
                    subcategoryName.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subcategoryName.trim(),
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isMember) ...[
            // Already Joined view: "View Circle" primary action
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: onViewCircle ?? onSeeRequest,
                icon: const Icon(Icons.groups_rounded, size: 18),
                label: const Text(
                  'View Circle',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryBlue,
                  foregroundColor: AppColor.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            if (onSeeRequest != null && onViewCircle != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: onSeeRequest,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                    side: BorderSide(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'See Request Details',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ] else ...[
            // Pending / In-progress view: "See Request" + "Submit Again"
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: onSeeRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPaymentRequired
                      ? AppColor.warning
                      : AppColor.primaryBlue,
                  foregroundColor: AppColor.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isPaymentRequired ? 'Complete Payment' : 'See Request',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            if (onSubmitAgain != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: onSubmitAgain,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                    side: BorderSide(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'Submit Again',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
