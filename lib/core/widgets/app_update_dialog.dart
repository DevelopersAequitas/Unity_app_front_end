import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_environment.dart';
import '../services/app_update_service.dart';
import '../theme/app_color.dart';
import '../theme/app_typography.dart';

class AppUpdateDialog extends StatefulWidget {
  final AppUpdateResult result;
  final VoidCallback? onDismiss;
  final bool isManualCheck;

  const AppUpdateDialog({
    super.key,
    required this.result,
    this.onDismiss,
    this.isManualCheck = false,
  });

  static Future<void> show(
    BuildContext context, {
    required AppUpdateResult result,
    VoidCallback? onDismiss,
    bool isManualCheck = false,
  }) {
    final isStrictForce = result.isForceUpdate && !isManualCheck;
    return showDialog(
      context: context,
      barrierDismissible: !isStrictForce,
      barrierColor: Colors.black.withValues(alpha: isStrictForce ? 0.85 : 0.6),
      builder: (ctx) => AppUpdateDialog(
        result: result,
        onDismiss: onDismiss,
        isManualCheck: isManualCheck,
      ),
    );
  }

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _isLaunching = false;
  static bool hasAutoRedirectedThisSession = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isManualCheck &&
        widget.result.isForceUpdate &&
        !hasAutoRedirectedThisSession) {
      hasAutoRedirectedThisSession = true;
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _handleUpdate();
          }
        });
      }
    }
  }

  Future<void> _handleUpdate() async {
    if (_isLaunching) return;

    setState(() => _isLaunching = true);

    try {
      final success = await AppUpdateService.instance.launchStoreUpdate();
      if (!mounted) return;

      if (widget.isManualCheck && success) {
        Navigator.of(context).pop();
      } else if (!success) {
        final fallbackUrl = !kIsWeb && Platform.isIOS
            ? AppEnvironment.appStoreUrl
            : AppEnvironment.playStoreUrl;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColor.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Text(
              'Could not open store automatically. Please visit:\n$fallbackUrl',
              style: const TextStyle(fontSize: 12.5, color: Colors.white),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLaunching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStrictForce = widget.result.isForceUpdate && !widget.isManualCheck;
    final isForceDisplay = widget.result.isForceUpdate;
    final config = widget.result.config;
    final targetVersion = config?.effectiveLatestVersion ?? 'Latest';
    final releaseNotes = config?.releaseNotes.trim() ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppColor.darkSurface : Colors.white;
    final textColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final subtitleColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return PopScope(
      canPop: !isStrictForce,
      child: Dialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 16,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Icon Badge
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isForceDisplay
                            ? [const Color(0xFFEF4444), const Color(0xFFDC2626)]
                            : [AppColor.primaryBlue, const Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isForceDisplay
                                      ? const Color(0xFFEF4444)
                                      : AppColor.primaryBlue)
                                  .withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      isForceDisplay
                          ? Icons.system_security_update_rounded
                          : Icons.system_update_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Title
                  Text(
                    isForceDisplay
                        ? 'Mandatory Update Required'
                        : 'New Update Available',
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Version Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (isForceDisplay
                                  ? const Color(0xFFEF4444)
                                  : AppColor.primaryBlue)
                              .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'v$targetVersion is now available',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isForceDisplay
                            ? const Color(0xFFEF4444)
                            : AppColor.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Description Message
                  // Text(
                  //   isForceDisplay
                  //       ? 'A critical update is required to continue using Peers Global Unity securely. Please update your application to continue.'
                  //       : 'A new version of Peers Global Unity is available with improved performance, networking tools, and bug fixes.',
                  //   textAlign: TextAlign.center,
                  //   style: TextStyle(
                  //     fontSize: 14,
                  //     height: 1.45,
                  //     color: subtitleColor,
                  //   ),
                  // ),

                  // Release Notes Box (if available)
                  if (releaseNotes.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 140),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColor.darkSurfaceSubtle
                            : AppColor.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppColor.darkBorder
                              : AppColor.lightBorder,
                          width: 0.8,
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 15,
                                  color: isForceDisplay
                                      ? const Color(0xFFEF4444)
                                      : AppColor.primaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "What's New:",
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              releaseNotes,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: textColor.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      if (!isStrictForce) ...[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              side: BorderSide(
                                color: isDark
                                    ? AppColor.darkBorder
                                    : AppColor.lightBorder,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onDismiss?.call();
                            },
                            child: Text(
                              'Later',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: subtitleColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isForceDisplay
                                ? const Color(0xFFEF4444)
                                : AppColor.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _isLaunching ? null : _handleUpdate,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isLaunching) ...[
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ] else ...[
                                Icon(
                                  !kIsWeb && Platform.isIOS
                                      ? Icons.apple
                                      : Icons.shop_rounded,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                              ],
                              const Text(
                                'Update Now',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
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
            ),
            // Top Right Dismiss Button (only when not strict force on startup)
            if (!isStrictForce)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: subtitleColor.withValues(alpha: 0.7),
                    size: 22,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDismiss?.call();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
