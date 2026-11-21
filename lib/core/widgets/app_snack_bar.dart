import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_typography.dart';
import '../utils/app_error_handler.dart';

class AppSnackBar {
  AppSnackBar._();

  static EdgeInsets _resolveMargin(EdgeInsets? margin, double? bottomMargin) {
    if (margin != null) return margin;
    if (bottomMargin != null) {
      return EdgeInsets.fromLTRB(16, 0, 16, bottomMargin);
    }
    return const EdgeInsets.all(16);
  }

  static void showError(
    BuildContext context,
    dynamic messageOrError, {
    EdgeInsets? margin,
    double? bottomMargin,
    Duration duration = const Duration(milliseconds: 2800),
    SnackBarAction? action,
  }) {
    final cleanMessage = AppErrorHandler.toUserFriendlyMessage(messageOrError);
    if (cleanMessage.isEmpty) return;

    final isDevErrorMode = AppErrorHandler.shouldExposeRawDevError;
    final effectiveDuration =
        isDevErrorMode && duration == const Duration(milliseconds: 2800)
            ? const Duration(seconds: 6)
            : duration;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          cleanMessage,
          maxLines: isDevErrorMode ? 8 : 4,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: isDevErrorMode ? 12.5 : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        action: action,
        backgroundColor: AppColor.error,
        behavior: SnackBarBehavior.floating,
        duration: effectiveDuration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: _resolveMargin(margin, bottomMargin),
      ),
    );
  }

  static void showSuccess(
    BuildContext context,
    String message, {
    EdgeInsets? margin,
    double? bottomMargin,
    Duration duration = const Duration(milliseconds: 2400),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColor.success,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: _resolveMargin(margin, bottomMargin),
      ),
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    EdgeInsets? margin,
    double? bottomMargin,
    Duration duration = const Duration(milliseconds: 2500),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColor.primaryBlue,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: _resolveMargin(margin, bottomMargin),
      ),
    );
  }

  static void showWarning(
    BuildContext context,
    String message, {
    EdgeInsets? margin,
    double? bottomMargin,
    Duration duration = const Duration(seconds: 5),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        action: action,
        backgroundColor: AppColor.warning,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: _resolveMargin(margin, bottomMargin),
      ),
    );
  }
}
