import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import '../../data/models/maintenance_model.dart';
import '../../services/maintenance_service.dart';
import '../widgets/maintenance_person_animation.dart';

/// Clean, simple, Peers Global brand-friendly maintenance screen.
/// - 100% small-screen friendly with zero RenderFlex overflow on any device
/// - Person/engineer doing maintenance animation
/// - Non-dismissible (PopScope)
/// - Clean ticking countdown timer
/// - Check status & Contact support actions
class MaintenanceScreen extends StatefulWidget {
  final MaintenanceModel? initialModel;

  const MaintenanceScreen({super.key, this.initialModel});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen>
    with SingleTickerProviderStateMixin {
  Timer? _countdownTimer;
  bool _isCheckingStatus = false;
  bool _hasAutoTriggeredEndCheck = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    MaintenanceService.instance.setScreenOpen(true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    // Live ticking countdown updates every second
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final model = _activeModel;
      final remaining = model.remainingActiveTime;

      if (remaining <= Duration.zero && !_hasAutoTriggeredEndCheck) {
        _hasAutoTriggeredEndCheck = true;
        _checkAgain(silent: true);
      }
      setState(() {});
    });

    MaintenanceService.instance.maintenanceNotifier.addListener(
      _onStateChanged,
    );
  }

  MaintenanceModel get _activeModel {
    return MaintenanceService.instance.currentMaintenance ??
        widget.initialModel ??
        const MaintenanceModel(
          status: 'active',
          isMaintenance: true,
          title: "We’re under maintenance",
          message:
              "We’re making a few improvements to the platform. The app will be back shortly. Thanks for waiting with us ❤️",
          supportEmail: 'support@peersunity.com',
        );
  }

  void _onStateChanged() {
    if (!mounted) return;
    final model = MaintenanceService.instance.currentMaintenance;
    if (model == null || !model.isMaintenanceActive) {
      MaintenanceService.instance.dismissMaintenanceScreen();
    } else {
      setState(() {});
    }
  }

  Future<void> _checkAgain({bool silent = false}) async {
    if (_isCheckingStatus) return;
    setState(() => _isCheckingStatus = true);

    try {
      final updated = await MaintenanceService.instance.checkMaintenanceStatus(
        force: true,
      );

      if (!mounted) return;

      if (updated == null || !updated.isMaintenanceActive) {
        if (!silent) {
          AppSnackBar.showSuccess(
            context,
            'Platform is back online! Welcome back.',
          );
        }
        MaintenanceService.instance.dismissMaintenanceScreen();
      } else {
        if (!silent) {
          AppSnackBar.showInfo(
            context,
            'Maintenance is still in progress. Please check again shortly.',
          );
        }
      }
    } catch (_) {
      if (!silent && mounted) {
        AppSnackBar.showInfo(
          context,
          'Unable to verify maintenance status right now. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingStatus = false);
      }
    }
  }

  String _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  Future<void> _contactSupport(String email) async {
    final cleanEmail = email.trim().isNotEmpty
        ? email.trim()
        : 'support@peersunity.com';
    final emailUri = Uri(
      scheme: 'mailto',
      path: cleanEmail,
      query: _encodeQueryParameters({
        'subject': 'Peers Unity App - Maintenance Inquiry',
        'body':
            'Hi Support Team,\n\nI am contacting regarding the app maintenance window.\n\nThank you.',
      }),
    );

    try {
      final launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppSnackBar.showInfo(context, 'Please email support at: $cleanEmail');
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.showInfo(context, 'Support contact: $cleanEmail');
      }
    }
  }

  @override
  void dispose() {
    MaintenanceService.instance.maintenanceNotifier.removeListener(
      _onStateChanged,
    );
    _countdownTimer?.cancel();
    _pulseController.dispose();
    MaintenanceService.instance.setScreenOpen(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = _activeModel;
    final remaining = model.remainingActiveTime;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {},
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final screenHeight = constraints.maxHeight;

              // Responsive animation size that is prominent and fills the screen nicely
              final animationSize = math.min(
                270.0,
                math.min(screenWidth * 0.72, screenHeight * 0.36),
              );

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 4),

                    // 1. Status Pill Badge
                    _buildStatusBadge(),

                    const SizedBox(height: 10),

                    // 2. Big Animated Lottie Maintenance (With multi-layer fallback)
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: animationSize,
                        maxWidth: animationSize * 1.35,
                      ),
                      child: Lottie.asset(
                        'assets/animationes/Mobile App Maintenance.json',
                        fit: BoxFit.contain,
                        repeat: true,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.asset(
                          'assets/images/maintenance_illustration.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              MaintenancePersonAnimation(
                            size: animationSize,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 3. Title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                      ),
                      child: Text(
                        model.title,
                        textAlign: TextAlign.center,
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          fontSize: 22,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // 4. Message
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      child: Text(
                        model.message,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: const Color(0xFF64748B),
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 5. Clean, Fitted Countdown Timer (No overflow)
                    _buildCountdownCard(remaining, screenWidth),

                    const SizedBox(height: 16),

                    // 6. Action Buttons (Directly below timer, no wasted gap)
                    _buildActionButtons(model),

                    const SizedBox(height: 14),

                    // 7. Support Contact
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.headset_mic_outlined,
                          size: 14,
                          color: AppColor.lightTextDisabled,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Need help? ',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColor.lightTextDisabled,
                            fontSize: 12,
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              _contactSupport(model.supportEmail),
                          child: Text(
                            model.supportEmail,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColor.primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Clean "SYSTEM MAINTENANCE" badge
  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _pulseController,
            child: Container(
              width: 7.5,
              height: 7.5,
              decoration: const BoxDecoration(
                color: Color(0xFFE11D48), // Crimson pulse
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 7),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColor.brandGradient.createShader(bounds),
            child: Text(
              'SYSTEM MAINTENANCE',
              style: AppTypography.labelSmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Responsive Countdown Card wrapped with FittedBox so it never overflows horizontally
  Widget _buildCountdownCard(Duration remaining, double screenWidth) {
    final days = remaining.inDays;
    final hours = remaining.inHours.remainder(24);
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);
    final isFinished = remaining <= Duration.zero;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: AppColor.primaryBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'ESTIMATED TIME REMAINING',
                style: AppTypography.labelSmall.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isFinished)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  'Finalizing platform checks...',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (days > 0) ...[
                    _buildTimeUnit(days.toString().padLeft(2, '0'), 'DAYS'),
                    _buildTimeDivider(),
                  ],
                  _buildTimeUnit(hours.toString().padLeft(2, '0'), 'HOURS'),
                  _buildTimeDivider(),
                  _buildTimeUnit(minutes.toString().padLeft(2, '0'), 'MINS'),
                  _buildTimeDivider(),
                  _buildTimeUnit(seconds.toString().padLeft(2, '0'), 'SECS'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(String value, String label) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: const Color(0xFF94A3B8),
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }

  /// Action Buttons (Check Status & Contact Support)
  Widget _buildActionButtons(MaintenanceModel model) {
    return Column(
      children: [
        // Primary Brand Gradient Button: Check If Back Online
        SizedBox(
          width: double.infinity,
          height: 46,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColor.brandGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primaryBlue.withValues(alpha: 0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _isCheckingStatus ? null : () => _checkAgain(),
                child: Center(
                  child: _isCheckingStatus
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Check If Back Online',
                              style: AppTypography.titleSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Secondary Outlined Button: Contact Support
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: () => _contactSupport(model.supportEmail),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.mail_outline_rounded,
                  color: Color(0xFF334155),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Contact Support',
                  style: AppTypography.titleSmall.copyWith(
                    color: const Color(0xFF334155),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
