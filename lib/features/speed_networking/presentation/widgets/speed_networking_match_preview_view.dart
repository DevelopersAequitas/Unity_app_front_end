import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/peer_profile_entity.dart';
import 'speed_networking_block_confirm_dialog.dart';
import 'speed_networking_preview_profile_card.dart';

class SpeedNetworkingMatchPreviewView extends StatelessWidget {
  final PeerProfileEntity peer;
  final int secondsRemaining;
  final bool isAcceptedByMe;
  final bool peerAccepted;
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
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final isUrgent = secondsRemaining <= 5;

    return Scaffold(
      backgroundColor:
          isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _PreviewHeaderRow(
                    secondsRemaining: secondsRemaining,
                    isUrgent: isUrgent,
                    peerAccepted: peerAccepted,
                    isAcceptedByMe: isAcceptedByMe,
                    peerName: peer.name,
                    borderColor: borderColor,
                    textSecondary: textSecondary,
                    onOpenBlockedPeers: onOpenBlockedPeers,
                    onLeave: onLeave,
                  ),
                  const SizedBox(height: 16),
                  SpeedNetworkingPreviewProfileCard(peer: peer),
                  const SizedBox(height: 24),
                  if (!isAcceptedByMe) ...[
                    PrimaryPillButton(
                      label: 'Connect (${secondsRemaining}s)',
                      iconData: Icons.videocam_outlined,
                      height: 48,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onAccept();
                      },
                    ),
                    const SizedBox(height: 12),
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
                          label: 'Skip',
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
                          backgroundColor:
                              AppColor.error.withValues(alpha: 0.08),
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
    );
  }
}

class _PreviewHeaderRow extends StatelessWidget {
  final int secondsRemaining;
  final bool isUrgent;
  final bool peerAccepted;
  final bool isAcceptedByMe;
  final String peerName;
  final Color borderColor;
  final Color textSecondary;
  final VoidCallback onOpenBlockedPeers;
  final VoidCallback onLeave;

  const _PreviewHeaderRow({
    required this.secondsRemaining,
    required this.isUrgent,
    required this.peerAccepted,
    required this.isAcceptedByMe,
    required this.peerName,
    required this.borderColor,
    required this.textSecondary,
    required this.onOpenBlockedPeers,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        peerAccepted && !isAcceptedByMe ? AppColor.success : AppColor.primaryBlue;
    final badgeText = peerAccepted && !isAcceptedByMe
        ? 'PEER READY'
        : 'MATCH FOUND';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_outlined, size: 16, color: badgeColor),
              const SizedBox(width: 4),
              Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: badgeColor,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isUrgent
                    ? AppColor.error.withValues(alpha: 0.12)
                    : AppColor.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUrgent
                      ? AppColor.error.withValues(alpha: 0.4)
                      : borderColor,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: isUrgent ? AppColor.error : textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${secondsRemaining}s',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isUrgent ? AppColor.error : textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onOpenBlockedPeers,
              tooltip: 'Blocked Peers',
              icon: const Icon(
                Icons.block_outlined,
                size: 20,
                color: AppColor.error,
              ),
            ),
            IconButton(
              onPressed: onLeave,
              tooltip: 'Leave Session',
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ],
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
                const Text(
                  'Connect Request Sent',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColor.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Waiting for $peerName to connect... (${secondsRemaining}s)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textSecondary,
                  ),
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
                  style: TextStyle(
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
