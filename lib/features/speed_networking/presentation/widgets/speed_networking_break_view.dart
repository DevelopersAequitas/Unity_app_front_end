import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingBreakView extends StatelessWidget {
  final int secondsRemaining;
  final int totalDurationSeconds;
  final PeerProfileEntity? incomingPeer;
  final VoidCallback onResumeEarly;
  final VoidCallback onAcceptIncoming;
  final VoidCallback onDeclineIncoming;
  final VoidCallback onLeave;

  const SpeedNetworkingBreakView({
    super.key,
    required this.secondsRemaining,
    required this.totalDurationSeconds,
    this.incomingPeer,
    required this.onResumeEarly,
    required this.onAcceptIncoming,
    required this.onDeclineIncoming,
    required this.onLeave,
  });

  String _formatTime(int totalSecs) {
    final m = totalSecs ~/ 60;
    final s = totalSecs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF1E2230) : AppColor.white;
    final borderColor = isDark ? const Color(0xFF2C3246) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? AppColor.white : AppColor.darkBackground;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final progress = totalDurationSeconds > 0
        ? (secondsRemaining / totalDurationSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Circular Break Progress
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 6,
                              backgroundColor: borderColor,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFEAB308),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.coffee_rounded,
                                color: Color(0xFFEAB308),
                                size: 30,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(secondsRemaining),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'On a Short Break',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take a sip of water, review your notes, or recharge. We\'ll notify you when an unmatched peer seeks to connect.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: textSecondary,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Ready Early Button
                      PrimaryPillButton(
                        label: 'Ready Early? Find Next Peer',
                        iconData: Icons.bolt_rounded,
                        height: 50,
                        onPressed: onResumeEarly,
                      ),
                      const SizedBox(height: 20),

                      // Leave Button
                      TextButton.icon(
                        onPressed: onLeave,
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: const Text('Leave Speed Collaboration'),
                        style: TextButton.styleFrom(
                          foregroundColor: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Incoming Peer Request Banner (when another searching attendee is paired with user)
            if (incomingPeer != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Material(
                  elevation: 12,
                  borderRadius: BorderRadius.circular(16),
                  color: surfaceColor,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColor.primaryBlue.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColor.primaryBlue.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.bolt_rounded,
                                      size: 14, color: AppColor.primaryBlue),
                                  SizedBox(width: 4),
                                  Text(
                                    'PEER REQUEST',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.primaryBlue,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor:
                                  AppColor.primaryBlue.withValues(alpha: 0.15),
                              backgroundImage: incomingPeer!.avatarUrl.isNotEmpty
                                  ? NetworkImage(incomingPeer!.avatarUrl)
                                  : null,
                              child: incomingPeer!.avatarUrl.isEmpty
                                  ? Text(
                                      incomingPeer!.name.isNotEmpty
                                          ? incomingPeer!.name[0].toUpperCase()
                                          : 'P',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primaryBlue,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    incomingPeer!.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    incomingPeer!.designation.isNotEmpty
                                        ? incomingPeer!.designation
                                        : (incomingPeer!.company.isNotEmpty
                                            ? incomingPeer!.company
                                            : 'Wants to connect with you!'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onDeclineIncoming,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  side: BorderSide(color: borderColor),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Stay on Break'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: PrimaryPillButton(
                                label: 'Accept & Connect',
                                iconData: Icons.video_call_rounded,
                                height: 42,
                                onPressed: onAcceptIncoming,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
