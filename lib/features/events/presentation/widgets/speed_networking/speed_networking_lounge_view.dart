import 'package:flutter/material.dart';
import 'package:unity_app/core/constants/app_colors.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_match_entity.dart';

class SpeedNetworkingLoungeView extends StatelessWidget {
  final SpeedNetworkingMatchEntity match;
  final VoidCallback onCheckNow;
  final VoidCallback onExit;
  final bool isChecking;

  const SpeedNetworkingLoungeView({
    super.key,
    required this.match,
    required this.onCheckNow,
    required this.onExit,
    this.isChecking = false,
  });

  @override
  Widget build(BuildContext context) {
    final nextRound = match.currentRound + 1;
    final bool hasMetAll = match.hasMetAllPeers;
    final bool isCompleted = match.eventStatus == 'completed' || match.roundPhase == 'completed';
    final bool isLobby = match.roundPhase == 'lobby' || match.eventStatus == 'pending' || match.currentRound == 0;

    String badgeText;
    Color badgeColor;
    IconData badgeIcon;
    IconData heroIcon;
    String titleText;
    String descText;
    String? attendeesText;

    if (isCompleted) {
      badgeText = 'SESSION COMPLETE';
      badgeColor = const Color(0xFF10B981);
      badgeIcon = Icons.check_circle_rounded;
      heroIcon = Icons.celebration_rounded;
      titleText = 'Event Concluded!';
      descText = 'Thank you for networking! All speed networking rounds for this event have finished. You can now follow up with your new connections.';
    } else if (hasMetAll) {
      badgeText = 'ALL ATTENDEES MET';
      badgeColor = const Color(0xFF10B981);
      badgeIcon = Icons.check_circle_outline_rounded;
      heroIcon = Icons.celebration_rounded;
      titleText = "You've Met Everyone!";
      descText = "There are no new unmet attendees in this session right now. You can stay in the lounge for new members to join, or exit whenever you're ready.";
    } else if (isLobby) {
      badgeText = 'EVENT LOBBY';
      badgeColor = AppColors.primary;
      badgeIcon = Icons.meeting_room_outlined;
      heroIcon = Icons.sensors_rounded;
      titleText = 'Waiting for Host to Start...';
      descText = 'The event host will initiate Round 1 shortly. Your video and microphone will connect automatically when the round begins.';
      if (match.activeAttendeesCount > 0) {
        attendeesText = '${match.activeAttendeesCount} members in the lobby';
      }
    } else {
      badgeText = 'ROUND ${match.currentRound > 0 ? match.currentRound : 1} STANDBY';
      badgeColor = AppColors.warning;
      badgeIcon = Icons.coffee_outlined;
      heroIcon = Icons.people_outline_rounded;
      titleText = 'You are on Break this Round';
      descText = 'You have a short break for Round ${match.currentRound > 0 ? match.currentRound : 1}. You are auto-prioritized for Round $nextRound as soon as it begins.';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(badgeIcon, size: 16, color: badgeColor),
                  const SizedBox(width: 6),
                  Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                heroIcon,
                size: 38,
                color: badgeColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              titleText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              descText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.45,
              ),
            ),
            if (attendeesText != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      attendeesText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            if (!isCompleted) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isLobby
                        ? 'Listening for host start...'
                        : 'Checking for active round...',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: isChecking ? null : onCheckNow,
                  icon: isChecking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.refresh, size: 16),
                  label: Text(
                    isChecking
                        ? 'Checking Status...'
                        : (isLobby ? 'Refresh Lobby Status' : 'Check Round Status'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextButton(
              onPressed: onExit,
              child: Text(
                isCompleted || hasMetAll ? 'Exit Session & View Connections' : 'Leave Session',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
