import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../bloc/speed_networking_state.dart';

class SpeedNetworkingNextPeerView extends StatelessWidget {
  final NextPeerRequiredReason reason;
  final String? previousPeerName;
  final bool noPeersAvailable;
  final String? errorMessage;
  final bool isSearching;
  final VoidCallback onFindNextPeer;
  final VoidCallback onOpenBlockedPeers;
  final VoidCallback onLeave;

  const SpeedNetworkingNextPeerView({
    super.key,
    required this.reason,
    this.previousPeerName,
    this.noPeersAvailable = false,
    this.errorMessage,
    this.isSearching = false,
    required this.onFindNextPeer,
    required this.onOpenBlockedPeers,
    required this.onLeave,
  });

  String _subtitleText() {
    if (errorMessage != null && errorMessage!.trim().isNotEmpty) {
      return errorMessage!;
    }
    if (noPeersAvailable || reason == NextPeerRequiredReason.noPeersAvailable) {
      return 'No suitable peers are available right now. Please try again in a moment.';
    }
    switch (reason) {
      case NextPeerRequiredReason.blocked:
        final name = previousPeerName?.trim() ?? '';
        return name.isNotEmpty
            ? '$name has been blocked and will not be suggested again. Tap below when you are ready for another peer.'
            : 'That peer has been blocked. Tap below when you are ready for another peer.';
      case NextPeerRequiredReason.peerSkipped:
        final name = previousPeerName?.trim() ?? '';
        return name.isNotEmpty
            ? '$name moved on to another match. Tap below to find another suitable peer.'
            : "We're finding another suitable peer for you.";
      case NextPeerRequiredReason.suggestionExpired:
      case NextPeerRequiredReason.peerDidNotRespond:
        return 'The match suggestion expired before both peers connected. Tap below to find another suitable peer.';
      case NextPeerRequiredReason.skipped:
      case NextPeerRequiredReason.noPeersAvailable:
        return "We're finding another suitable peer for you.";
    }
  }

  IconData _statusIcon() {
    if (errorMessage != null && errorMessage!.trim().isNotEmpty) {
      return Icons.wifi_off_rounded;
    }
    if (noPeersAvailable || reason == NextPeerRequiredReason.noPeersAvailable) {
      return Icons.people_outline_rounded;
    }
    switch (reason) {
      case NextPeerRequiredReason.blocked:
        return Icons.block_outlined;
      case NextPeerRequiredReason.suggestionExpired:
      case NextPeerRequiredReason.peerDidNotRespond:
        return Icons.hourglass_empty_rounded;
      case NextPeerRequiredReason.skipped:
      case NextPeerRequiredReason.peerSkipped:
      case NextPeerRequiredReason.noPeersAvailable:
        return Icons.person_search_rounded;
    }
  }

  String _statusBadgeLabel() {
    if (errorMessage != null && errorMessage!.trim().isNotEmpty) {
      return 'CONNECTION INTERRUPTED';
    }
    if (noPeersAvailable || reason == NextPeerRequiredReason.noPeersAvailable) {
      return 'NO PEERS AVAILABLE YET';
    }
    switch (reason) {
      case NextPeerRequiredReason.blocked:
        return 'PEER BLOCKED';
      case NextPeerRequiredReason.peerSkipped:
        return 'MATCH CLOSED';
      case NextPeerRequiredReason.suggestionExpired:
      case NextPeerRequiredReason.peerDidNotRespond:
        return 'SUGGESTION EXPIRED';
      case NextPeerRequiredReason.skipped:
      case NextPeerRequiredReason.noPeersAvailable:
        return 'PEER SKIPPED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.white;

    final isWarning =
        reason == NextPeerRequiredReason.blocked ||
        (errorMessage != null && errorMessage!.isNotEmpty);
    final accentColor = isWarning ? AppColor.error : AppColor.primaryBlue;

    return Scaffold(
      backgroundColor: isDark
          ? AppColor.darkBackground
          : AppColor.lightScaffoldBg,
      body: AppGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ResponsiveContainer(
                maxWidth: 460,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: isDark ? 0.18 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _statusBadgeLabel(),
                        style: AppTypography.labelSmall.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryBlue.withValues(
                              alpha: isDark ? 0.2 : 0.08,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: isSearching
                            ? const SizedBox(
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColor.primaryBlue,
                                ),
                              )
                            : Icon(
                                _statusIcon(),
                                size: 36,
                                color: accentColor,
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Find Your Next Peer',
                      style: AppTypography.titleLarge.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                        letterSpacing: -0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        _subtitleText(),
                        style: AppTypography.bodyMedium.copyWith(
                          color: textSecondary,
                          fontWeight: FontWeight.w400,
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 32),
                    PrimaryPillButton(
                      label: isSearching
                          ? 'Finding Next Peer...'
                          : (noPeersAvailable ||
                                  (errorMessage != null &&
                                      errorMessage!.isNotEmpty))
                              ? 'Try Again'
                              : 'Find Next Peer',
                      iconData: Icons.person_search_rounded,
                      height: 52,
                      isLoading: isSearching,
                      onPressed: isSearching
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              onFindNextPeer();
                            },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: isSearching ? null : onOpenBlockedPeers,
                          icon: const Icon(
                            Icons.block_outlined,
                            size: 17,
                            color: AppColor.error,
                          ),
                          label: Text(
                            'Blocked Peers',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        TextButton.icon(
                          onPressed: isSearching ? null : onLeave,
                          icon: Icon(
                            Icons.logout_rounded,
                            size: 17,
                            color: textSecondary,
                          ),
                          label: Text(
                            'Leave Session',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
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
