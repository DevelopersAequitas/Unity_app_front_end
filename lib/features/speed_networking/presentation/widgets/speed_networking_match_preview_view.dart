import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/peer_profile_entity.dart';
import 'speed_networking_block_confirm_dialog.dart';
import 'speed_networking_preview_profile_card.dart';

class SpeedNetworkingMatchPreviewView extends StatelessWidget {
  final PeerProfileEntity peer;
  final int secondsRemaining;
  final bool isAcceptedByMe;
  final bool peerAccepted;
  final bool isConnecting;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onBlock;
  final VoidCallback onOpenBlockedPeers;
  final VoidCallback onLeave;

  const SpeedNetworkingMatchPreviewView({
    super.key,
    required this.peer,
    required this.secondsRemaining,
    this.isAcceptedByMe = false,
    this.peerAccepted = false,
    this.isConnecting = false,
    required this.onAccept,
    required this.onDecline,
    required this.onBlock,
    required this.onOpenBlockedPeers,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final isUrgent = secondsRemaining <= 5;

    return Scaffold(
      backgroundColor: isDark
          ? AppColor.darkBackground
          : AppColor.lightScaffoldBg,
      body: AppGradientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    _PreviewHeaderRow(
                      secondsRemaining: secondsRemaining,
                      isUrgent: isUrgent,
                      peerAccepted: peerAccepted,
                      isAcceptedByMe: isAcceptedByMe,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                      onOpenBlockedPeers: onOpenBlockedPeers,
                      onLeave: onLeave,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SpeedNetworkingPreviewProfileCard(
                        peer: peer,
                        peerAccepted: peerAccepted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!isAcceptedByMe) ...[
                      _GlowingContinueButton(
                        secondsRemaining: secondsRemaining,
                        onPressed: isConnecting ? null : onAccept,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Auto-connects in ${secondsRemaining}s unless skipped',
                        style: AppTypography.bodySmall.copyWith(
                          color: textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
                      _WaitingStatusBanner(
                        peerName: peer.name,
                        secondsRemaining: secondsRemaining,
                        textSecondary: textSecondary,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: _ActionOutlineButton(
                            icon: Icons.skip_next_outlined,
                            label: 'Skip (${secondsRemaining}s)',
                            foreground: textPrimary,
                            borderColor: borderColor,
                            backgroundColor: isDark
                                ? AppColor.darkSurface
                                : AppColor.white,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onDecline();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionOutlineButton(
                            icon: Icons.block_outlined,
                            label: 'Block',
                            foreground: AppColor.error,
                            borderColor: AppColor.error.withValues(alpha: 0.4),
                            backgroundColor: AppColor.error.withValues(
                              alpha: 0.08,
                            ),
                            onTap: () => SpeedNetworkingBlockConfirmDialog.show(
                              context,
                              peerName: peer.name,
                              onConfirm: onBlock,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewHeaderRow extends StatelessWidget {
  final int secondsRemaining;
  final bool isUrgent;
  final bool peerAccepted;
  final bool isAcceptedByMe;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;
  final VoidCallback onOpenBlockedPeers;
  final VoidCallback onLeave;

  const _PreviewHeaderRow({
    required this.secondsRemaining,
    required this.isUrgent,
    required this.peerAccepted,
    required this.isAcceptedByMe,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
    required this.onOpenBlockedPeers,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final isReady = peerAccepted && !isAcceptedByMe;
    final badgeColor = isReady ? AppColor.success : AppColor.primaryBlue;
    final badgeText = isReady ? 'Peer Ready' : 'Match Found';
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.white;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container(
            //   width: 7,
            //   height: 7,
            //   decoration: BoxDecoration(
            //     color: badgeColor,
            //     shape: BoxShape.circle,
            //   ),
            // ),
            // const SizedBox(width: 7),
            // Icon(
            //   isReady ? Icons.check_circle_rounded : Icons.bolt_rounded,
            //   size: 15,
            //   color: badgeColor,
            // ),
            // const SizedBox(width: 5),
            // Text(
            //   badgeText,
            //   style: AppTypography.labelLarge.copyWith(
            //     fontSize: 12.5,
            //     fontWeight: FontWeight.w700,
            //     color: badgeColor,
            //   ),
            // ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container(
            //   height: 36,
            //   padding: const EdgeInsets.symmetric(horizontal: 12),
            //   decoration: BoxDecoration(
            //     color: isUrgent
            //         ? AppColor.error.withValues(alpha: isDark ? 0.18 : 0.09)
            //         : surfaceColor,
            //     borderRadius: BorderRadius.circular(18),
            //     border: Border.all(
            //       color: isUrgent
            //           ? AppColor.error.withValues(alpha: 0.5)
            //           : borderColor,
            //       width: 1.1,
            //     ),
            //   ),
            //   child: Row(
            //     mainAxisSize: MainAxisSize.min,
            //     children: [
            //       Icon(
            //         isUrgent
            //             ? Icons.timer_rounded
            //             : Icons.hourglass_top_rounded,
            //         size: 15,
            //         color: isUrgent ? AppColor.error : AppColor.primaryBlue,
            //       ),
            //       const SizedBox(width: 5),
            //       Text(
            //         '${secondsRemaining}s',
            //         style: AppTypography.labelLarge.copyWith(
            //           fontSize: 12.5,
            //           fontWeight: FontWeight.w700,
            //           color: isUrgent ? AppColor.error : textPrimary,
            //           fontFeatures: const [FontFeature.tabularFigures()],
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(width: 8),
            // _HeaderActionButton(
            //   icon: Icons.block_outlined,
            //   tooltip: 'Blocked Peers',
            //   color: AppColor.error,
            //   backgroundColor: surfaceColor,
            //   borderColor: borderColor,
            //   isDark: isDark,
            //   onTap: onOpenBlockedPeers,
            // ),
            // const SizedBox(width: 8),
            // _HeaderActionButton(
            //   icon: Icons.close_rounded,
            //   tooltip: 'Leave Speed Collaboration',
            //   color: textSecondary,
            //   backgroundColor: surfaceColor,
            //   borderColor: borderColor,
            //   isDark: isDark,
            //   onTap: onLeave,
            // ),
          ],
        ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final bool isDark;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(child: Icon(icon, size: 18, color: color)),
          ),
        ),
      ),
    );
  }
}

class _GlowingContinueButton extends StatefulWidget {
  final int secondsRemaining;
  final VoidCallback? onPressed;

  const _GlowingContinueButton({
    required this.secondsRemaining,
    required this.onPressed,
  });

  @override
  State<_GlowingContinueButton> createState() => _GlowingContinueButtonState();
}

class _GlowingContinueButtonState extends State<_GlowingContinueButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _glowAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 4.0, end: 14.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.015).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        final t = _animController.value;
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primaryBlue.withValues(
                    alpha: 0.30 + (t * 0.20),
                  ),
                  blurRadius: _glowAnimation.value,
                  spreadRadius: 0.5,
                  offset: const Offset(0, 3),
                ),
                BoxShadow(
                  color: AppColor.primaryPink.withValues(
                    alpha: 0.18 + (t * 0.16),
                  ),
                  blurRadius: _glowAnimation.value + 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: PrimaryPillButton(
              label: 'Continue',
              iconData: Icons.videocam_rounded,
              height: 50,
              onPressed: widget.onPressed == null
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      widget.onPressed!();
                    },
            ),
          ),
        );
      },
    );
  }
}

class _WaitingStatusBanner extends StatelessWidget {
  final String peerName;
  final int secondsRemaining;
  final Color textSecondary;
  final bool isDark;

  const _WaitingStatusBanner({
    required this.peerName,
    required this.secondsRemaining,
    required this.textSecondary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.success.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.success.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColor.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready to Continue',
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColor.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Waiting for $peerName... auto-connects in ${secondsRemaining}s',
                  style: AppTypography.bodySmall.copyWith(color: textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionOutlineButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foreground;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _ActionOutlineButton({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.borderColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: foreground,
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
